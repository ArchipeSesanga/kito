using System.Net;
using System.Net.Http.Json;
using Microsoft.AspNetCore.Mvc;

public class ErrorFormatTests(KitoApiFactory factory)
    : IClassFixture<KitoApiFactory>
{
    [Fact]
    public async Task Unknown_route_returns_problem_json_with_correlation_id()
    {
        var client = factory.CreateClient();

        var response = await client.GetAsync("/api/v1/does-not-exist");

        Assert.Equal(HttpStatusCode.NotFound, response.StatusCode);
        Assert.Equal("application/problem+json", response.Content.Headers.ContentType?.MediaType);
        var problem = await response.Content.ReadFromJsonAsync<ProblemDetails>();
        Assert.True(problem!.Extensions.ContainsKey("correlationId"));
    }
}