using System.Net;
using Microsoft.AspNetCore.Mvc.Testing;

namespace SimpleRDBMSRestfulAPI.Tests;

public class SmokeTests(WebApplicationFactory<Program> factory) : IClassFixture<WebApplicationFactory<Program>>
{
    [Fact]
    public async Task DbTypes_endpoint_responds()
    {
        var client = factory.CreateClient();
        var response = await client.GetAsync("/api/connection/db-type");
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        Assert.Contains("POSTGRES", await response.Content.ReadAsStringAsync());
    }
}
