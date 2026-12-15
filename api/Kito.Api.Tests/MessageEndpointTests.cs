using System.Net;
using System.Net.Http.Json;
using Kito.Application.Contracts;
using Kito.Domain;
using Kito.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;

public class MessageEndpointTests(KitoApiFactory factory) : IClassFixture<KitoApiFactory>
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

    private Task<Seeded> Seed() => InDb(TestData.SeedAsync);

    private Task<HttpResponseMessage> Send(Seeded s, User from, User to, string text, Guid? id = null) =>
        As(from).PostAsJsonAsync($"/api/v1/centres/{s.Centre.Id}/messages",
                                 new { id = id ?? Guid.NewGuid(), toUserId = to.Id, text });

    private async Task<List<MyMessage>> Inbox(User user) =>
        (await As(user).GetFromJsonAsync<List<MyMessage>>("/api/v1/messages"))!;

    [Fact]
    public async Task The_person_gets_the_message_and_nobody_else_does()
    {
        var s = await Seed();

        Assert.Equal(HttpStatusCode.NoContent, (await Send(s, s.Teacher, s.Parent, "  Closed on Friday  ")).StatusCode);

        var message = Assert.Single(await Inbox(s.Parent));
        Assert.Equal("Closed on Friday", message.Text);
        Assert.False(message.IsRead);
        Assert.Empty(await Inbox(s.Stranger));
        Assert.Empty(await Inbox(s.Teacher));
    }

    [Fact]
    public async Task Someone_with_no_role_here_can_get_a_message()
    {
        var s = await Seed();
        await Send(s, s.Teacher, s.Stranger, "Welcome");
        Assert.Single(await Inbox(s.Stranger));
    }

    [Fact]
    public async Task An_admin_can_send_too()
    {
        var s = await Seed();
        await InDb(async db =>
        {
            db.Add(new Membership { Id = Guid.NewGuid(), UserId = s.Stranger.Id, CentreId = s.Centre.Id, Role = Role.Admin });
            return await db.SaveChangesAsync();
        });
        Assert.Equal(HttpStatusCode.NoContent, (await Send(s, s.Stranger, s.Parent, "Hi")).StatusCode);
    }

    [Fact]
    public async Task Only_staff_at_this_centre_can_send()
    {
        var s = await Seed();
        var other = await Seed();

        foreach (var sender in new[] { s.Parent, s.Stranger, other.Teacher })
            Assert.Equal(HttpStatusCode.NotFound, (await Send(s, sender, s.Parent, "Hi")).StatusCode);
        Assert.Empty(await Inbox(s.Parent));
    }

    [Fact]
    public async Task Every_route_needs_a_login()
    {
        var c = factory.CreateClient();
        Assert.Equal(HttpStatusCode.Unauthorized, (await c.GetAsync("/api/v1/messages")).StatusCode);
        Assert.Equal(HttpStatusCode.Unauthorized,
            (await c.PostAsJsonAsync("/api/v1/messages/read", new { ids = Array.Empty<Guid>() })).StatusCode);
        Assert.Equal(HttpStatusCode.Unauthorized,
            (await c.PostAsJsonAsync($"/api/v1/centres/{Guid.NewGuid()}/messages",
                new { id = Guid.NewGuid(), toUserId = Guid.NewGuid(), text = "Hi" })).StatusCode);
    }

    [Fact]
    public async Task Sending_the_same_id_twice_sends_one_message()
    {
        var s = await Seed();
        var id = Guid.NewGuid();
        await Send(s, s.Teacher, s.Parent, "Hi", id);
        Assert.Equal(HttpStatusCode.NoContent, (await Send(s, s.Teacher, s.Parent, "Hi", id)).StatusCode);
        Assert.Single(await Inbox(s.Parent));
    }

    [Fact]
    public async Task Empty_or_long_text_is_refused()
    {
        var s = await Seed();
        foreach (var text in new[] { "", "   ", new string('a', 1001) })
            Assert.Equal(HttpStatusCode.BadRequest, (await Send(s, s.Teacher, s.Parent, text)).StatusCode);
        Assert.Equal(HttpStatusCode.NoContent, (await Send(s, s.Teacher, s.Parent, new string('a', 1000))).StatusCode);
    }

    [Fact]
    public async Task An_unknown_person_gives_404()
    {
        var s = await Seed();
        Assert.Equal(HttpStatusCode.NotFound,
            (await Send(s, s.Teacher, new User { Id = Guid.NewGuid(), FirebaseUid = "", Email = "", DisplayName = "", AppId = "" }, "Hi")).StatusCode);
    }

    [Fact]
    public async Task Newest_first_and_only_my_own_can_be_marked_as_read()
    {
        var s = await Seed();
        await Send(s, s.Teacher, s.Parent, "First");
        await Send(s, s.Teacher, s.Parent, "Second");
        var inbox = await Inbox(s.Parent);
        Assert.Equal(["Second", "First"], inbox.Select(m => m.Text));

        var ids = new { ids = new[] { inbox[0].Id } };
        // Someone else asks: nothing changes
        Assert.Equal(HttpStatusCode.NoContent, (await As(s.Stranger).PostAsJsonAsync("/api/v1/messages/read", ids)).StatusCode);
        Assert.All(await Inbox(s.Parent), m => Assert.False(m.IsRead));

        Assert.Equal(HttpStatusCode.NoContent, (await As(s.Parent).PostAsJsonAsync("/api/v1/messages/read", ids)).StatusCode);
        Assert.Equal([true, false], (await Inbox(s.Parent)).Select(m => m.IsRead));
    }
}
