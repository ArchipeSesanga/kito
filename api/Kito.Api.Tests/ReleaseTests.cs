using System.Net.Http.Json;
using System.Text.Json;
using System.Text.Json.Serialization;
using Kito.Application.Contracts;
using Kito.Infrastructure.Persistence;
using Kito.Domain;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;

public class ReleaseTests(KitoApiFactory factory) : IClassFixture<KitoApiFactory>
{
    // The API sends enums as words ("Saved"), so read them the same way
    private static readonly JsonSerializerOptions Json = new(JsonSerializerDefaults.Web)
        { Converters = { new JsonStringEnumConverter() } };

    private HttpClient As(string uid)
    {
        var c = factory.CreateClient();
        c.DefaultRequestHeaders.Add("X-Test-User", uid);
        return c;
    }

    // Seeds a centre/child/teacher and a valid code for today
    private async Task<(Seeded s, PickupCode code)> SeedWithCode(bool cancelled = false)
    {
        using var scope = factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<KitoDbContext>();
        var s = await TestData.SeedAsync(db);
        var code = new PickupCode
        {
            Id = Guid.NewGuid(), ChildId = s.Child.Id, CentreId = s.Centre.Id,
            CollectorName = "Test Collector", BackupCode = "KT-" + Guid.NewGuid().ToString("N")[..6].ToUpper(),
            ValidFrom = DateTimeOffset.UtcNow.AddHours(-1), ValidUntil = DateTimeOffset.UtcNow.AddHours(2),
            CreatedByUserId = s.Parent.Id, CreatedAt = DateTimeOffset.UtcNow,
            CancelledAt = cancelled ? DateTimeOffset.UtcNow.AddMinutes(-10) : null,
        };
        db.PickupCodes.Add(code);
        await db.SaveChangesAsync();
        return (s, code);
    }

    private static object Release(Guid codeId, string device) => new[]
    {
        new { id = Guid.NewGuid(), pickupCodeId = codeId, releasedAt = DateTimeOffset.UtcNow,
              verifiedOffline = true, idChecked = false, deviceId = device }
    };

    [Fact]
    public async Task Two_phones_using_the_same_code_at_the_same_moment_only_one_release_counts()
    {
        var (s, code) = await SeedWithCode();
        var teacher = As(s.Teacher.FirebaseUid);

        // Two phones upload a release for the SAME code at the SAME time
        var responses = await Task.WhenAll(
            teacher.PostAsJsonAsync("/api/v1/releases", Release(code.Id, "phone-A")),
            teacher.PostAsJsonAsync("/api/v1/releases", Release(code.Id, "phone-B")));

        var outcomes = new List<ReleaseResult>();
        foreach (var r in responses)
            outcomes.AddRange((await r.Content.ReadFromJsonAsync<List<ReleaseResult>>(Json))!);

        Assert.Single(outcomes, o => o.Outcome == ReleaseOutcome.Saved);
        Assert.Single(outcomes, o => o.Outcome == ReleaseOutcome.CodeAlreadyUsed);

        using var scope = factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<KitoDbContext>();
        Assert.Equal(1, await db.Releases.CountAsync(x => x.PickupCodeId == code.Id));
    }

    [Fact]
    public async Task A_code_cancelled_after_the_phone_synced_is_saved_but_flagged()
    {
        var (s, code) = await SeedWithCode(cancelled: true);

        var response = await As(s.Teacher.FirebaseUid)
            .PostAsJsonAsync("/api/v1/releases", Release(code.Id, "phone-A"));
        var result = (await response.Content.ReadFromJsonAsync<List<ReleaseResult>>(Json))!.Single();

        Assert.Equal(ReleaseOutcome.Saved, result.Outcome);   // the child really left: keep the record
        Assert.True(result.CodeWasCancelled);                 // ...but flag it for the alert
    }
}