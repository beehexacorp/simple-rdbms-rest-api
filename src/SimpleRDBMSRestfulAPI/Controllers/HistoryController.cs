using System.ComponentModel.DataAnnotations;
using System.Runtime.CompilerServices;
using System.Text;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Extensions.Logging;
using SimpleRDBMSRestfulAPI.Security;

namespace SimpleRDBMSRestfulAPI.Controllers;
[Route("api/[controller]")]
[ApiController]
public partial class HistoryController(ILogger<HistoryController> logger, ApiOptions apiOptions) : ControllerBase
{
    [System.Text.RegularExpressions.GeneratedRegex(@"^log[0-9]{0,12}\.txt$")]
    private static partial System.Text.RegularExpressions.Regex LogFileName();

    private string? ResolveLogFile(string fileName) =>
        LogFileName().IsMatch(fileName) ? Path.Join(apiOptions.DataDirectory, fileName) : null;

    [HttpGet("logs")]
    public IActionResult GetHistoryLogs([FromQuery(Name = "ts")] long unixTimestamp)
    {
        // Convert Unix timestamp to DateTime
        var date = DateTimeOffset.FromUnixTimeMilliseconds(unixTimestamp).DateTime;

        // Get the current application folder
        // Get all files in the application directory matching the log file pattern
        var matchingFiles = Directory.EnumerateFiles(apiOptions.DataDirectory, "log*.txt")
            .Where(file => IsFileDateMatch(file, date))
            .Select(file => Path.GetFileName(file)) // Return only the file name
            .ToList();

        return Ok(matchingFiles.Select(f => new
        {
            filename = f
        }));
    }

    [HttpGet("log-detail")]
    public IActionResult GetLogFileContent([FromQuery(Name = "fn")][Required] string fileName)
    {
        var filePath = string.IsNullOrWhiteSpace(fileName) ? null : ResolveLogFile(fileName);
        if (filePath == null)
        {
            return BadRequest("Invalid file name.");
        }

        // Check if the file exists
        if (!System.IO.File.Exists(filePath))
        {
            return NotFound($"File '{fileName}' not found.");
        }

        string content = ReadLogFileContent(filePath);
        return Ok(content);
    }


    [HttpGet("download")]
    public IActionResult Download([FromQuery(Name = "fn")][Required] string fileName)
    {
        var filePath = string.IsNullOrWhiteSpace(fileName) ? null : ResolveLogFile(fileName);
        if (filePath == null)
        {
            return BadRequest("Invalid file name.");
        }

        // Check if the file exists
        if (!System.IO.File.Exists(filePath))
        {
            return NotFound($"File '{fileName}' not found.");
        }

        var fileStream = new FileStream(filePath, FileMode.Open, FileAccess.Read, FileShare.ReadWrite);

        // Return the file as a downloadable attachment
        return File(fileStream, "text/plain", fileName);
    }
    private string ReadLogFileContent(string filePath)
    {
        try
        {
            using var fileStream = new FileStream(filePath, FileMode.Open, FileAccess.Read, FileShare.ReadWrite);
            using var reader = new StreamReader(fileStream);
            return reader.ReadToEnd();
        }
        catch (IOException ex)
        {
            throw new InvalidOperationException($"Failed to read log file: {ex.Message}", ex);
        }
    }
    private bool IsFileDateMatch(string filePath, DateTime targetDate)
    {
        // Extract date and hour from the filename
        var fileName = Path.GetFileNameWithoutExtension(filePath); // e.g., "log2024072410"
        if (fileName == null || !fileName.StartsWith("log"))
        {
            return false;
        }

        // Match the filename pattern "logYYYYMMDDhh"
        var datePart = fileName.Substring(3); // "2024072410"
        if (datePart.Length != 10 || !datePart.All(char.IsDigit))
        {
            return false;
        }

        // Parse the date and hour from the filename
        var year = int.Parse(datePart.Substring(0, 4));
        var month = int.Parse(datePart.Substring(4, 2));
        var day = int.Parse(datePart.Substring(6, 2));

        // Compare the file's date with the target date
        var fileDate = new DateTime(year, month, day);
        return fileDate.Date == targetDate.Date;
    }
}