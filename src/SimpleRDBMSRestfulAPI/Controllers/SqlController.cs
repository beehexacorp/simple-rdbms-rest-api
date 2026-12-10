using System.ComponentModel.DataAnnotations;
using Microsoft.AspNetCore.Mvc;
using SimpleRDBMSRestfulAPI.Models;

// For more information on enabling Web API for empty projects, visit https://go.microsoft.com/fwlink/?LinkID=397860

namespace SimpleRDBMSRestfulAPI.Controllers;

[Route("api/[controller]")]
[ApiController]
public class SqlController : ControllerBase
{

    // TODO: /api/sql/update
    // TODO: /api/sql/insert

    // /api/sql/query
    [HttpPost("{connectionId}/query")]
    public IActionResult GetData(
        [FromRoute] Guid connectionId,
        [FromBody, Required] QueryRequestMetadata queryRequest)
    {
        return StatusCode(StatusCodes.Status503ServiceUnavailable,
            "SQL query execution is disabled until a database-enforced read-only policy is available.");
    }
}
