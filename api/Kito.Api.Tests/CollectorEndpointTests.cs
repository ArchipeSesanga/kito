using System.Net;
using System.Net.Http.Json;
using Kito.Application.Contracts;
using Kito.Infrastructure.Persistence;
using Kito.Domain;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;

public class CollectorEndpointTests(KitoApiFactory factory) : IClassFixture<KitoApiFactory>
{
    private HttpClient As(User user)
    {
        var c = factory.CreateClient();
        c.DefaultRequestHeaders.Add("X-Test-User", user.FirebaseUid);
        return c;
    }

    private async Task<T> InDb<T>(Func<KitoDbContext, Task<T>> work)
    {
        using var scope = factory.Services.CreateScope();
        return await work(scope.ServiceProvider.GetRequiredService<KitoDbContext>());
    }

    // A family, where the "stranger" may or may not have verified their email
    private Task<Seeded> Seed(bool strangerVerified = true) => InDb(async db =>
    {
        var s = await TestData.SeedAsync(db);
        s.Stranger.EmailVerified = strangerVerified;
        await db.SaveChangesAsync();
        return s;
    });

    private static object KitoUser(string appIdOrEmail) => new { appIdOrEmail };
    private static object NoAccount(string email) => new { firstName = "Gogo", lastName = "Test", email };

    private async Task<MyCollector> Add(Seeded s, object body)
    {
        var response = await As(s.Parent).PostAsJsonAsync("/api/v1/collectors", body);
        response.EnsureSuccessStatusCode();
        return (await response.Content.ReadFromJsonAsync<MyCollector>())!;
    }

    private async Task<CollectorLookupResponse> Lookup(Seeded s, string query)
    {
        var response = await As(s.Parent).PostAsJsonAsync("/api/v1/collectors/lookup", new { query });
        response.EnsureSuccessStatusCode();
        return (await response.Content.ReadFromJsonAsync<CollectorLookupResponse>())!;
    }

    [Fact]
    public async Task Lookup_needs_a_whole_email_or_app_id()
    {
        var s = await Seed();

        Assert.True((await Lookup(s, s.Stranger.Email.ToUpperInvariant())).Found);
        Assert.Equal(s.Stranger.DisplayName, (await Lookup(s, s.Stranger.AppId)).DisplayName);
        Assert.False((await Lookup(s, s.Stranger.AppId[..^1])).Found);   // part of an App ID
        Assert.False((await Lookup(s, s.Parent.AppId)).Found);           // myself
    }

    [Fact]
    public async Task The_eleventh_lookup_in_a_minute_gets_429_but_others_are_not_blocked()
    {
        var s = await Seed();
        var other = await Seed();
        for (var i = 0; i < 10; i++) await Lookup(s, "nobody@kito.test"); // these must all succeed

        var blocked = await As(s.Parent).PostAsJsonAsync("/api/v1/collectors/lookup", new { query = "nobody@kito.test" });

        Assert.Equal(HttpStatusCode.TooManyRequests, blocked.StatusCode);
        Assert.Equal("application/problem+json", blocked.Content.Headers.ContentType?.MediaType);
        await Lookup(other, "nobody@kito.test"); // another parent has their own count
    }

    [Fact]
    public async Task An_unverified_user_cannot_be_found_or_invited()
    {
        var s = await Seed(strangerVerified: false);

        Assert.False((await Lookup(s, s.Stranger.Email)).Found);
        Assert.False((await Lookup(s, s.Stranger.AppId)).Found);
        var response = await As(s.Parent).PostAsJsonAsync("/api/v1/collectors", KitoUser(s.Stranger.Email));
        Assert.Equal(HttpStatusCode.NotFound, response.StatusCode);
    }

    [Fact]
    public async Task Someone_who_is_not_a_parent_gets_404_from_lookup_and_add()
    {
        var s = await Seed();

        var lookup = await As(s.Teacher).PostAsJsonAsync("/api/v1/collectors/lookup", new { query = s.Stranger.Email });
        var add = await As(s.Teacher).PostAsJsonAsync("/api/v1/collectors", KitoUser(s.Stranger.Email));

        Assert.Equal(HttpStatusCode.NotFound, lookup.StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, add.StatusCode);
    }

    [Fact]
    public async Task Adding_the_same_person_twice_at_once_makes_one_collector()
    {
        var s = await Seed();
        var parent = As(s.Parent);

        foreach (var body in new[] { KitoUser(s.Stranger.AppId), NoAccount("gogo@example.com") })
        {
            var both = await Task.WhenAll(parent.PostAsJsonAsync("/api/v1/collectors", body),
                                          parent.PostAsJsonAsync("/api/v1/collectors", body));
            Assert.All(both, r => Assert.Equal(HttpStatusCode.OK, r.StatusCode));
        }

        var list = await parent.GetFromJsonAsync<List<MyCollector>>("/api/v1/collectors");
        Assert.Equal(["EmailOnly", "Pending"], list!.Select(c => c.Status).Order());
    }

    [Fact]
    public async Task Sending_both_forms_at_once_gives_400()
    {
        var s = await Seed();

        var response = await As(s.Parent).PostAsJsonAsync("/api/v1/collectors",
            new { appIdOrEmail = s.Stranger.AppId, email = "gogo@example.com" });

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
    }

    [Fact]
    public async Task Another_user_does_not_see_my_collectors()
    {
        var s = await Seed();
        await Add(s, NoAccount("gogo@example.com"));

        var theirs = await As(s.Teacher).GetFromJsonAsync<List<MyCollector>>("/api/v1/collectors");
        var noAccount = await As(new User { FirebaseUid = "nobody", Email = "", DisplayName = "", AppId = "" })
            .GetAsync("/api/v1/collectors");

        Assert.Empty(theirs!);
        Assert.Equal(HttpStatusCode.NotFound, noAccount.StatusCode);
    }

    [Theory]
    [InlineData("accept", "Accepted")]
    [InlineData("decline", "Declined")]
    public async Task Only_the_invited_user_can_see_and_answer_a_request(string action, string status)
    {
        var s = await Seed();
        var collector = await Add(s, KitoUser(s.Stranger.Email));
        var url = $"/api/v1/collector-requests/{collector.Id}/{action}";

        var requests = await As(s.Stranger).GetFromJsonAsync<List<CollectorRequestResponse>>("/api/v1/collector-requests");
        Assert.Equal(collector.Id, Assert.Single(requests!).Id);
        Assert.Empty((await As(s.Teacher).GetFromJsonAsync<List<CollectorRequestResponse>>("/api/v1/collector-requests"))!);
        // Not even the parent who sent it can answer it
        Assert.Equal(HttpStatusCode.NotFound, (await As(s.Parent).PostAsync(url, null)).StatusCode);

        Assert.Equal(HttpStatusCode.NoContent, (await As(s.Stranger).PostAsync(url, null)).StatusCode);
        Assert.Equal(HttpStatusCode.NoContent, (await As(s.Stranger).PostAsync(url, null)).StatusCode); // repeat

        var mine = await As(s.Parent).GetFromJsonAsync<List<MyCollector>>("/api/v1/collectors");
        Assert.Equal(status, Assert.Single(mine!).Status);
    }

    [Fact]
    public async Task Removing_a_collector_cancels_only_their_codes_that_could_still_be_used()
    {
        var s = await Seed();
        var collector = await Add(s, NoAccount("gogo@example.com"));
        PickupCode Code(int validHours) => new()
        {
            Id = Guid.NewGuid(), ChildId = s.Child.Id, CentreId = s.Centre.Id, CollectorId = collector.Id,
            CollectorName = "Gogo Test", BackupCode = "KT-" + Guid.NewGuid().ToString("N")[..6].ToUpper(),
            ValidFrom = DateTimeOffset.UtcNow.AddHours(-5), ValidUntil = DateTimeOffset.UtcNow.AddHours(validHours),
            CreatedByUserId = s.Parent.Id, CreatedAt = DateTimeOffset.UtcNow,
        };
        var open = Code(2);
        var expired = Code(-1);
        await InDb(db => { db.PickupCodes.AddRange(open, expired); return db.SaveChangesAsync(); });
        var url = $"/api/v1/collectors/{collector.Id}";

        Assert.Equal(HttpStatusCode.NotFound, (await As(s.Stranger).DeleteAsync(url)).StatusCode);
        Assert.Equal(HttpStatusCode.NoContent, (await As(s.Parent).DeleteAsync(url)).StatusCode);
        Assert.Equal(HttpStatusCode.NoContent, (await As(s.Parent).DeleteAsync(url)).StatusCode); // repeat

        var codes = await InDb(db => db.PickupCodes.Where(p => p.CollectorId == collector.Id).ToListAsync());
        Assert.NotNull(codes.Single(p => p.Id == open.Id).CancelledAt);
        Assert.Null(codes.Single(p => p.Id == expired.Id).CancelledAt);
        Assert.Empty((await As(s.Parent).GetFromJsonAsync<List<MyCollector>>("/api/v1/collectors"))!);
        // The parent can add the same person again
        Assert.NotEqual(collector.Id, (await Add(s, NoAccount("gogo@example.com"))).Id);
    }
}
