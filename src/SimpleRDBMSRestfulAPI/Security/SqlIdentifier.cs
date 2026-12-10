using System.Text.RegularExpressions;

namespace SimpleRDBMSRestfulAPI.Security;

/// <summary>Validation for identifiers that are pasted into SQL text (they cannot be bound as parameters).</summary>
public static partial class SqlIdentifier
{
    // name, schema.name or catalog.schema.name; letters, digits, _ $ #, not starting with a digit
    [GeneratedRegex(@"^[\p{L}_][\p{L}\p{N}_$#]{0,127}(\.[\p{L}_][\p{L}\p{N}_$#]{0,127}){0,2}$")]
    private static partial Regex QualifiedName();

    [GeneratedRegex(@"^[\p{L}_][\p{L}\p{N}_$#]{0,127}$")]
    private static partial Regex SimpleName();

    // col [ASC|DESC] [, col [ASC|DESC]]*
    [GeneratedRegex(@"^\s*[\p{L}_][\p{L}\p{N}_$#.]{0,255}(\s+(ASC|DESC))?(\s*,\s*[\p{L}_][\p{L}\p{N}_$#.]{0,255}(\s+(ASC|DESC))?)*\s*$", RegexOptions.IgnoreCase)]
    private static partial Regex OrderByList();

    public static string EnsureQualifiedName(string? value, string what)
    {
        if (string.IsNullOrWhiteSpace(value) || !QualifiedName().IsMatch(value))
        {
            throw new ArgumentException($"Invalid {what}: only letters, digits, _ $ # and dots between parts are allowed.");
        }
        return value;
    }

    public static string EnsureSimpleName(string? value, string what)
    {
        if (string.IsNullOrWhiteSpace(value) || !SimpleName().IsMatch(value))
        {
            throw new ArgumentException($"Invalid {what} '{value}': only letters, digits, _ $ # are allowed.");
        }
        return value;
    }

    public static string? EnsureOrderBy(string? value)
    {
        if (string.IsNullOrWhiteSpace(value))
        {
            return null;
        }
        if (!OrderByList().IsMatch(value))
        {
            throw new ArgumentException("Invalid orderBy: use 'column [ASC|DESC], ...'.");
        }
        return value.Trim();
    }

    public static int EnsureNonNegativeInt(object? value, string what)
    {
        var text = value switch
        {
            System.Text.Json.JsonElement e => e.ToString(),
            null => null,
            _ => Convert.ToString(value, System.Globalization.CultureInfo.InvariantCulture),
        };
        if (!int.TryParse(text, System.Globalization.NumberStyles.None, System.Globalization.CultureInfo.InvariantCulture, out var n))
        {
            throw new ArgumentException($"{what} must be a non-negative integer.");
        }
        return n;
    }
}
