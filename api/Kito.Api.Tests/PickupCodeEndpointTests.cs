using System.Net;
using System.Net.Http.Json;
using Kito.Application.Contracts;
using Kito.Domain;
using Kito.Infrastructure.Persistence;
using Microsoft.Extensions.DependencyInjection;

public class PickupCodeEndpointTests(KitoApiFactory factory) : IClassFixture<KitoApiFactory>
{
    private HttpClient As(string firebaseUid)
    {
        var c = factory.CreateClient();
        c.DefaultRequestHeaders.Add("X-Test-User", firebaseUid);
        return c;
    }

    private async Task<Seeded> Seed()
    {
        using var scope = factory.Services.CreateScope();
        return await TestData.SeedAsync(scope.ServiceProvider.GetRequiredService<KitoDbContext>());
    }

    private static object Tomorrow(Guid childId) => new
    {
        childId, collectorId = (Guid?)null,
        date = DateOnly.FromDateTime(DateTime.UtcNow.AddDays(1)).ToString("yyyy-MM-dd"),
        from = "15:00", until = "18:00",
    };

    [Fact]
    public async Task Someone_who_is_not_the_parent_gets_404()
    {
        var s = await Seed();
        var r = await As(s.Stranger.FirebaseUid).PostAsJsonAsync("/api/v1/pickup-codes", Tomorrow(s.Child.Id));
        Assert.Equal(HttpStatusCode.NotFound, r.StatusCode);
    }

    [Fact]
    public async Task A_window_that_has_already_ended_is_refused()
    {
        var s = await Seed();
        // The first minute of today in South Africa
        var today = SaTime.Today(TimeProvider.System).ToString("yyyy-MM-dd");

        var r = await As(s.Parent.FirebaseUid).PostAsJsonAsync("/api/v1/pickup-codes", new
        {
            childId = s.Child.Id, collectorId = (Guid?)null,
            date = today, from = "00:00", until = "00:01",
        });

        Assert.Equal(HttpStatusCode.BadRequest, r.StatusCode);
    }

    [Fact]
    public async Task A_cancelled_code_shows_up_in_the_teachers_sync_list()
    {
        var s = await Seed();
        var parent = As(s.Parent.FirebaseUid);

        var created = await parent.PostAsJsonAsync("/api/v1/pickup-codes", Tomorrow(s.Child.Id));
        created.EnsureSuccessStatusCode();
        var code = await created.Content.ReadFromJsonAsync<PickupCodeResponse>();

        (await parent.PostAsync($"/api/v1/pickup-codes/{code!.Id}/cancel", null)).EnsureSuccessStatusCode();

        var list = await As(s.Teacher.FirebaseUid)
            .GetFromJsonAsync<CancelledCodesResponse>($"/api/v1/centres/{s.Centre.Id}/cancelled-pickup-codes");
        Assert.Contains(code.Id, list!.CancelledCodeIds);
    }
}