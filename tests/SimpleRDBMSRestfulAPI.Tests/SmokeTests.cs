using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using MessagePack;
using Microsoft.AspNetCore.Mvc.Testing;

namespace SimpleRDBMSRestfulAPI.Tests;

public class SmokeTests(WebApplicationFactory<Program> factory) : IClassFixture<WebApplicationFactory<Program>>
{
    [Fact]
    public async Task DatabaseTypesEndpointSupportsJson()
    {
        using var client = factory.CreateClient();
        var engines = await client.GetFromJsonAsync<Dictionary<int, string>>("/api/connection/db-type");

        Assert.NotNull(engines);
        Assert.Contains("POSTGRES", engines.Values);
    }

    [Fact]
    public async Task DatabaseTypesEndpointSupportsMessagePack()
    {
        using var client = factory.CreateClient();
        client.DefaultRequestHeaders.Accept.Add(new MediaTypeWithQualityHeaderValue("application/x-msgpack"));
        using var response = await client.GetAsync("/api/connection/db-type");

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        Assert.Equal("application/x-msgpack", response.Content.Headers.ContentType?.MediaType);
        var engines = MessagePackSerializer.Deserialize<Dictionary<int, string>>(
            await response.Content.ReadAsByteArrayAsync());
        Assert.Contains("POSTGRES", engines.Values);
    }
}
