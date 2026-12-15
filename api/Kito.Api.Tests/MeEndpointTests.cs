using System.Net;
using System.Net.Http.Json;
using Kito.Application.Contracts;
using Kito.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;

public class MeEndpointTests(KitoApiFactory factory) : IClassFixture<KitoApiFactory>
{
    // A Firebase login that may not have a Kito account yet
    private HttpClient As(string firebaseUid, string? email = null)
    {
        var c = factory.CreateClient();
        c.DefaultRequestHeaders.Add("X-Test-User", firebaseUid);
        if (email is not null) c.DefaultRequestHeaders.Add("X-Test-Email", email);
        return c;
    }

    private static string New(string prefix) => $"{prefix}{Guid.NewGuid():N}"[..20];

    private Task<HttpResponseMessage> Register(HttpClient client, string appId) =>
        client.PostAsJsonAsync("/api/v1/me", new CreateMeRequest("Thandi", appId));

    [Fact]
    public async Task First_login_creates_the_user_with_the_email_from_the_token()
    {
        var uid = New("uid");
        var appId = New("app");

        var response = await Register(As(uid, $"{uid}@Example.com"), appId);

        response.EnsureSuccessStatusCode();
        var me = await response.Content.ReadFromJsonAsync<MeResponse>();
        Assert.Equal(appId, me!.AppId);
        using var scope = factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<KitoDbContext>();
        var saved = await db.Users.SingleAsync(u => u.FirebaseUid == uid);
        Assert.Equal($"{uid}@example.com", saved.Email);
    }

    [Fact]
    public async Task Signing_up_makes_a_user_with_no_centre()
    {
        var uid = New("uid");
        var client = As(uid, $"{uid}@example.com");

        (await Register(client, New("app"))).EnsureSuccessStatusCode();
        var me = await client.GetFromJsonAsync<MeResponse>("/api/v1/me");

        Assert.Empty(me!.Memberships);
        Assert.Empty(me.Children);
    }

    [Fact]
    public async Task Every_call_refreshes_email_verified_from_the_token()
    {
        var uid = New("uid");
        var appId = New("app");
        async Task<bool> RegisterAndRead(string email, bool verified)
        {
            var client = As(uid, email);
            client.DefaultRequestHeaders.Add("X-Test-Email-Verified", verified ? "true" : "false");
            (await Register(client, appId)).EnsureSuccessStatusCode();
            using var scope = factory.Services.CreateScope();
            var db = scope.ServiceProvider.GetRequiredService<KitoDbContext>();
            return (await db.Users.SingleAsync(u => u.FirebaseUid == uid)).EmailVerified;
        }

        Assert.False(await RegisterAndRead($"{uid}@example.com", verified: false)); // just signed up
        Assert.True(await RegisterAndRead($"{uid}@example.com", verified: true));   // clicked the link
        // A verified token for a DIFFERENT email says nothing about the email we saved
        Assert.False(await RegisterAndRead($"new-{uid}@example.com", verified: true));
    }

    [Fact]
    public async Task Sending_it_twice_at_the_same_time_creates_one_user()
    {
        var uid = New("uid");
        var appId = New("app");
        var client = As(uid, $"{uid}@example.com");

        var responses = await Task.WhenAll(Register(client, appId), Register(client, appId));

        Assert.All(responses, r => Assert.Equal(HttpStatusCode.OK, r.StatusCode));
        using var scope = factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<KitoDbContext>();
        Assert.Equal(1, await db.Users.CountAsync(u => u.FirebaseUid == uid));
    }

    [Fact]
    public async Task An_app_id_that_is_taken_gives_409_even_with_capitals()
    {
        var appId = New("app");
        var first = New("uid");
        var second = New("uid");
        (await Register(As(first, $"{first}@example.com"), appId)).EnsureSuccessStatusCode();

        var response = await Register(As(second, $"{second}@example.com"), appId.ToUpperInvariant());

        Assert.Equal(HttpStatusCode.Conflict, response.StatusCode);
        Assert.Equal("application/problem+json", response.Content.Headers.ContentType?.MediaType);
    }

    [Theory]
    [InlineData("ab")]
    [InlineData("has space")]
    public async Task A_badly_formed_app_id_gives_400(string appId)
    {
        var uid = New("uid");

        var response = await Register(As(uid, $"{uid}@example.com"), appId);

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
    }

    [Fact]
    public async Task A_login_without_an_email_gives_400()
    {
        var response = await Register(As(New("uid")), New("app"));

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
    }

    [Fact]
    public async Task Someone_without_an_account_gets_404_not_another_users_profile()
    {
        var owner = New("uid");
        (await Register(As(owner, $"{owner}@example.com"), New("app"))).EnsureSuccessStatusCode();

        var response = await As(New("uid")).GetAsync("/api/v1/me");

        Assert.Equal(HttpStatusCode.NotFound, response.StatusCode);
    }
}
