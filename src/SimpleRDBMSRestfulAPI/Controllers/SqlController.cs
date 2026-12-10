using System.ComponentModel.DataAnnotations;
using System.Web;
using Microsoft.AspNetCore.Mvc;
using SimpleRDBMSRestfulAPI.Helpers;
using SimpleRDBMSRestfulAPI.Models;
using SimpleRDBMSRestfulAPI.Security;
using SimpleRDBMSRestfulAPI.Settings;

namespace SimpleRDBMSRestfulAPI.Controllers;

[Route("api/[controller]")]
[ApiController]
public class SqlController(
    IAppSettings appSettings,
    IServiceProvider serviceProvider,
    IReadOnlySqlValidator sqlValidator,
    ApiOptions apiOptions) : ControllerBase
{
    /// <summary>Runs one read-only SELECT. POST /api/sql/{connectionId}/query</summary>
    [HttpPost("{connectionId}/query")]
    public async Task<IActionResult> GetData(
        [FromRoute] Guid connectionId,
        [FromBody, Required] QueryRequestMetadata queryRequest)
    {
        if (!ModelState.IsValid)
        {
            return UnprocessableEntity(ModelState);
        }

        var connectionInfo = appSettings.GetRequiredConnectionInfo(connectionId);
        var decodedQuery = HttpUtility.UrlDecode(queryRequest.Query);
        sqlValidator.EnsureReadOnly(decodedQuery, connectionInfo.DbType);

        var dbHelper = serviceProvider.GetRequiredKeyedService<IDataHelper>(connectionInfo.DbType);
        var result = await dbHelper.GetData(connectionInfo, (decodedQuery, queryRequest.@params), apiOptions.Limits());
        return this.Rows(result);
    }
}
