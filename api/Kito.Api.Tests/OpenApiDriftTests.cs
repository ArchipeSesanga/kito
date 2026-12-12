using Microsoft.AspNetCore.Mvc.Testing;

public class OpenApiDriftTests(WebApplicationFactory<Program> factory)
    : IClassFixture<WebApplicationFactory<Program>>
{
    // api/openapi/v1.json, found from the test's run folder
    private static readonly string SavedFile = Path.GetFullPath(
        Path.Combine(AppContext.BaseDirectory, "../../../../openapi/v1.json"));

    [Fact]
    public async Task Saved_openapi_file_matches_the_real_api()
    {
        var live = await factory.CreateClient().GetStringAsync("/openapi/v1.json");

        // To update the saved file on purpose: UPDATE_OPENAPI=1 dotnet test
        if (Environment.GetEnvironmentVariable("UPDATE_OPENAPI") == "1")
        {
            Directory.CreateDirectory(Path.GetDirectoryName(SavedFile)!);
            await File.WriteAllTextAsync(SavedFile, live);
        }

        Assert.True(File.Exists(SavedFile),
            "openapi/v1.json is missing. Run: UPDATE_OPENAPI=1 dotnet test");
        var saved = await File.ReadAllTextAsync(SavedFile);
        Assert.True(saved == live,
            "The API changed but openapi/v1.json did not. Run: UPDATE_OPENAPI=1 dotnet test, then commit the file.");
    }
}