using System.Net;
using System.Net.Http.Json;

namespace SimpleRDBMSRestfulAPI.Tests;

[Collection("api")]
public class AuthenticationTests(ApiFactory factory)
{
    [Theory]
    [InlineData("GET", "/api/connection")]
    [InlineData("GET", "/api/connection/db-type")]
    [InlineData("POST", "/api/connection")]
    [InlineData("POST", "/api/connection/connect")]
    [InlineData("POST", "/api/sql/00000000-0000-0000-0000-000000000001/query")]
    [InlineData("POST", "/api/entity/00000000-0000-0000-0000-000000000001/query")]
    [InlineData("DELETE", "/api/entity/00000000-0000-0000-0000-000000000001/tables/users?id=1")]
    [InlineData("GET", "/api/history/logs?ts=0")]
    [InlineData("GET", "/api/history/download?fn=log.txt")]
    [InlineData("POST", "/notification-hub/negotiate?negotiateVersion=1")]
    public async Task Every_endpoint_requires_the_api_key(string method, string path)
    {
        var client = factory.CreateClient();
        var request = new HttpRequestMessage(new HttpMethod(method), path)
        {
            Content = method is "POST" or "PUT" ? JsonContent.Create(new { }) : null,
        };
        var response = await client.SendAsync(request);
        Assert.Equal(HttpStatusCode.Unauthorized, response.StatusCode);
    }

    [Fact]
    public async Task Wrong_key_is_rejected()
    {
        var client = factory.CreateClient();
        client.DefaultRequestHeaders.Add("X-API-Key", "not-the-right-key-at-all");
        var response = await client.GetAsync("/api/connection");
        Assert.Equal(HttpStatusCode.Unauthorized, response.StatusCode);
    }

    [Fact]
    public async Task Valid_key_is_accepted_via_header_and_bearer()
    {
        var viaHeader = await factory.CreateAuthenticatedClient().GetAsync("/api/connection/db-type");
        Assert.Equal(HttpStatusCode.OK, viaHeader.StatusCode);

        var client = factory.CreateClient();
        client.DefaultRequestHeaders.Authorization = new("Bearer", ApiFactory.ApiKey);
        var viaBearer = await client.GetAsync("/api/connection/db-type");
        Assert.Equal(HttpStatusCode.OK, viaBearer.StatusCode);
    }

    [Fact]
    public async Task Access_token_query_parameter_only_works_for_the_hub()
    {
        var client = factory.CreateClient();
        var api = await client.GetAsync($"/api/connection/db-type?access_token={ApiFactory.ApiKey}");
        Assert.Equal(HttpStatusCode.Unauthorized, api.StatusCode);

        var hub = await client.PostAsync($"/notification-hub/negotiate?negotiateVersion=1&access_token={ApiFactory.ApiKey}", null);
        Assert.Equal(HttpStatusCode.OK, hub.StatusCode);
    }

    [Fact]
    public async Task Swagger_is_off_in_production()
    {
        var response = await factory.CreateAuthenticatedClient().GetAsync("/swagger/v1/swagger.json");
        Assert.NotEqual(HttpStatusCode.OK, response.StatusCode);
    }

    [Fact]
    public async Task Security_headers_are_set()
    {
        var response = await factory.CreateAuthenticatedClient().GetAsync("/api/connection/db-type");
        Assert.Equal("nosniff", response.Headers.GetValues("X-Content-Type-Options").Single());
        Assert.Equal("DENY", response.Headers.GetValues("X-Frame-Options").Single());
    }

    [Fact]
    public async Task Write_endpoints_are_disabled_by_default()
    {
        var client = factory.CreateAuthenticatedClient();
        var id = Guid.NewGuid();
        var insert = await client.PostAsJsonAsync($"/api/entity/{id}/tables/users", new { name = "x" });
        var update = await client.PutAsJsonAsync($"/api/entity/{id}/tables/users?id=1", new { name = "x" });
        var delete = await client.DeleteAsync($"/api/entity/{id}/tables/users?id=1");
        Assert.Equal(HttpStatusCode.Forbidden, insert.StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden, update.StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden, delete.StatusCode);
    }

    [Fact]
    public async Task Unknown_connection_returns_404()
    {
        var response = await factory.CreateAuthenticatedClient().PostAsJsonAsync(
            $"/api/sql/{Guid.NewGuid()}/query", new { query = "SELECT 1", @params = new { } });
        Assert.Equal(HttpStatusCode.NotFound, response.StatusCode);
    }

    [Theory]
    [InlineData("../credentials.enc")]
    [InlineData("credentials.enc")]
    [InlineData("api-key.txt")]
    [InlineData("secret.key")]
    public async Task Log_endpoints_only_serve_log_files(string fileName)
    {
        var response = await factory.CreateAuthenticatedClient().GetAsync($"/api/history/download?fn={Uri.EscapeDataString(fileName)}");
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
    }
}
