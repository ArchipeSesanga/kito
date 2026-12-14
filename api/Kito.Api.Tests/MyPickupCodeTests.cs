using System.Net;
using System.Net.Http.Json;
using Kito.Application.Contracts;
using Kito.Domain;
using Kito.Infrastructure.Persistence;
using Microsoft.Extensions.DependencyInjection;

public class MyPickupCodeTests(KitoApiFactory factory) : IClassFixture<KitoApiFactory>
{
    private const string Url = "/api/v1/pickup-codes/mine";

    private HttpClient As(string uid)
    {
        var c = factory.CreateClient();
        c.DefaultRequestHeaders.Add("X-Test-User", uid);
        return c;
    }

    private Task<List<MyPickupCode>?> MineFor(User user) =>
        As(user.FirebaseUid).GetFromJsonAsync<List<MyPickupCode>>(Url);

    // A parent's code for a collector who has a Kito account (the "stranger" user)
    private async Task<(Seeded s, PickupCode code)> Seed(
        CollectorStatus status = CollectorStatus.Accepted,
        bool removed = false, bool cancelled = false, bool used = false, int endsInHours = 2)
    {
        using var scope = factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<KitoDbContext>();
        var s = await TestData.SeedAsync(db);
        var now = DateTimeOffset.UtcNow;
        var collector = new Collector
        {
            Id = Guid.NewGuid(), ParentUserId = s.Parent.Id, CollectorUserId = s.Stranger.Id,
            FirstName = "Test", LastName = "Collector", Status = status, CreatedAt = now,
            RemovedAt = removed ? now : null,
        };
        var code = new PickupCode
        {
            Id = Guid.NewGuid(), ChildId = s.Child.Id, CentreId = s.Centre.Id, CollectorId = collector.Id,
            CollectorName = "Test Collector", BackupCode = "KT-" + Guid.NewGuid().ToString("N")[..6].ToUpper(),
            ValidFrom = now.AddHours(-3), ValidUntil = now.AddHours(endsInHours),
            CreatedByUserId = s.Parent.Id, CreatedAt = now,
            CancelledAt = cancelled ? now : null,
        };
        db.AddRange(collector, code);
        if (used)
            db.Add(new Release
            {
                Id = Guid.NewGuid(), PickupCodeId = code.Id, ChildId = s.Child.Id,
                PractitionerUserId = s.Teacher.Id, ReleasedAt = now, ReceivedAt = now, DeviceId = "phone-A",
            });
        await db.SaveChangesAsync();
        return (s, code);
    }

    [Fact]
    public async Task The_collector_gets_the_code_to_show()
    {
        var (s, code) = await Seed();

        var mine = Assert.Single((await MineFor(s.Stranger))!);

        Assert.Equal(code.Id, mine.Id);
        Assert.Equal("Test", mine.ChildFirstName);
        Assert.Equal("Test Crèche", mine.CentreName);
        Assert.Equal(code.BackupCode, mine.BackupCode);
        Assert.True(mine.YouCollect);
        Assert.Equal(3, mine.QrToken.Split('.').Length); // a signed token
    }

    [Fact]
    public async Task The_parent_sees_the_code_they_made_but_is_not_the_collector()
    {
        var (s, code) = await Seed();

        var mine = Assert.Single((await MineFor(s.Parent))!);

        Assert.Equal(code.Id, mine.Id);
        Assert.False(mine.YouCollect);
    }

    [Fact]
    public async Task Anyone_else_sees_nothing()
    {
        var (s, _) = await Seed();

        Assert.Empty((await MineFor(s.Teacher))!);
    }

    [Theory]
    [InlineData(true, false, 2)]  // cancelled
    [InlineData(false, true, 2)]  // already used
    [InlineData(false, false, -1)] // expired
    public async Task A_code_that_cannot_be_used_is_left_out(bool cancelled, bool used, int endsInHours)
    {
        var (s, _) = await Seed(cancelled: cancelled, used: used, endsInHours: endsInHours);

        Assert.Empty((await MineFor(s.Stranger))!);
        Assert.Empty((await MineFor(s.Parent))!);
    }

    [Theory]
    [InlineData(CollectorStatus.Pending, false)]
    [InlineData(CollectorStatus.Declined, false)]
    [InlineData(CollectorStatus.Accepted, true)] // removed by the parent
    public async Task A_collector_who_is_not_trusted_sees_nothing(CollectorStatus status, bool removed)
    {
        var (s, _) = await Seed(status, removed);

        Assert.Empty((await MineFor(s.Stranger))!);
    }

    [Fact]
    public async Task Without_a_login_it_is_refused()
    {
        var response = await factory.CreateClient().GetAsync(Url);

        Assert.Equal(HttpStatusCode.Unauthorized, response.StatusCode);
    }
}
