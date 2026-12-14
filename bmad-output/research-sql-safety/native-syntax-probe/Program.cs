using System.Runtime.InteropServices;
using System.Text;
using System.Text.Json;

using var oracle = JsonDocument.Parse(File.ReadAllText(args[0]));
var passed = 0;
foreach (var fixture in oracle.RootElement.GetProperty("cases").EnumerateArray())
{
    var id = fixture.GetProperty("id").GetString();
    var sql = fixture.GetProperty("sql").GetString()!;
    var bytes = new UTF8Encoding(false, true).GetBytes(sql + "\0");
    var native = Pg.Parse(bytes);
    try
    {
        var expected = fixture.GetProperty("expect");
        if (expected.GetProperty("syntax").GetString() == "parse_rejected")
        {
            Require(native.Error != IntPtr.Zero, id, "native rejected invalid SQL");
            var info = Marshal.PtrToStructure<Pg.Error>(native.Error);
            Require(info.Cursor > 0, id, "native cursor evidence");
            Console.WriteLine($"{id}: parser rejection, cursor {info.Cursor}");
            passed++;
            continue;
        }
        Require(native.Error == IntPtr.Zero && native.Tree != IntPtr.Zero, id, "native parse result");
        using var tree = JsonDocument.Parse(Marshal.PtrToStringUTF8(native.Tree)!);
        Require(tree.RootElement.GetProperty("version").GetInt32() == 180006, id, "version");
        var roots = tree.RootElement.TryGetProperty("stmts", out var statements)
            ? statements.EnumerateArray().ToArray()
            : Array.Empty<JsonElement>();
        var expectedRoots = expected.GetProperty("roots").EnumerateArray().ToArray();
        Require(roots.Length == expectedRoots.Length, id, "root count");
        for (var i = 0; i < roots.Length; i++)
        {
            var entry = roots[i];
            var start = Number(entry, "stmt_location");
            var length = Number(entry, "stmt_len");
            var span = expectedRoots[i].GetProperty("span");
            var end = length > 0 ? start + length : bytes.Length - 1;
            Require(start == span[0].GetInt32() && end == span[1].GetInt32(), id, "root span");
            Require(entry.GetProperty("stmt").EnumerateObject().Single().Name == expectedRoots[i].GetProperty("tag").GetString(), id, "root tag");
        }
        var slots = Parameters(tree.RootElement).OrderBy(p => p.Start).ToArray();
        var expectedSlots = expected.GetProperty("parameters").EnumerateArray().ToArray();
        Require(slots.Length == expectedSlots.Length, id, "slot count");
        for (var i = 0; i < slots.Length; i++)
        {
            var (start, ordinal) = slots[i];
            var span = expectedSlots[i].GetProperty("span");
            var marker = Encoding.UTF8.GetBytes(string.Concat((char)36, ordinal));
            Require(ordinal == expectedSlots[i].GetProperty("ordinal").GetInt32() && start == span[0].GetInt32(), id, "slot identity");
            int end = span[1].GetInt32();
            Require(bytes.AsSpan(start, end - start).SequenceEqual(marker), id, "slot source bytes");
        }
        Console.WriteLine($"{id}: raw AST and byte ranges agree");
        passed++;
    }
    finally
    {
        Pg.Free(native);
    }
}
Console.WriteLine($"{passed} native syntax cases passed");

static int Number(JsonElement item, string name) => item.TryGetProperty(name, out var value) ? value.GetInt32() : 0;
static void Require(bool ok, string? id, string label)
{
    if (!ok) throw new InvalidOperationException($"{id}: {label}");
}
static IEnumerable<(int Start, int Ordinal)> Parameters(JsonElement item)
{
    if (item.ValueKind == JsonValueKind.Object)
        foreach (var p in item.EnumerateObject())
            if (p.Name == "ParamRef") yield return (Number(p.Value, "location"), Number(p.Value, "number"));
            else foreach (var param in Parameters(p.Value)) yield return param;
    if (item.ValueKind == JsonValueKind.Array)
        foreach (var child in item.EnumerateArray())
            foreach (var param in Parameters(child)) yield return param;
}
static class Pg
{
    [StructLayout(LayoutKind.Sequential)]
    public struct Result { public IntPtr Tree, Stderr, Error; }

    [StructLayout(LayoutKind.Sequential)]
    public struct Error
    {
        public IntPtr Message, Function, File;
        public int Line, Cursor;
        public IntPtr Context;
    }

    [DllImport("pg_query", EntryPoint = "pg_query_parse", CallingConvention = CallingConvention.Cdecl)]
    public static extern Result Parse(byte[] input);

    [DllImport("pg_query", EntryPoint = "pg_query_free_parse_result", CallingConvention = CallingConvention.Cdecl)]
    public static extern void Free(Result result);
}
