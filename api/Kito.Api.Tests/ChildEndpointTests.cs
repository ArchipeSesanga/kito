using System.Net;
using System.Net.Http.Json;
using Kito.Application.Contracts;
using Kito.Infrastructure.Persistence;
using Kito.Domain;
using Microsoft.Extensions.DependencyInjection;

public class ChildEndpointTests(KitoApiFactory factory) : IClassFixture<KitoApiFactory>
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

    private Task<HttpResponseMessage> Get(User user, Guid childId) => As(user).GetAsync($"/api/v1/children/{childId}");

    [Fact]
    public async Task A_parent_sees_the_fees_and_only_unpaid_ones_are_owed()
    {
        var s = await Seed();
        await InDb(async db =>
        {
            FeeCharge Fee(long cents, DateTimeOffset? paidAt) => new()
            {
                Id = Guid.NewGuid(), ChildId = s.Child.Id, AmountCents = cents,
                Description = "School fees", DueDate = new DateOnly(2026, 1, 1), PaidAt = paidAt,
            };
            db.AddRange(Fee(35000, null), Fee(5000, null), Fee(99900, DateTimeOffset.UtcNow));
            return await db.SaveChangesAsync();
        });

        var child = await (await Get(s.Parent, s.Child.Id)).Content.ReadFromJsonAsync<ChildDetailResponse>();

        Assert.Equal(s.Child.FirstName, child!.FirstName);
        Assert.Equal(s.Centre.Name, child.CentreName);
        Assert.Equal("Sunflowers", child.ClassName);
        Assert.Equal(40000, child.FeesOwedCents);
        Assert.Equal(3, child.Fees!.Count);
    }

    [Fact]
    public async Task Attendance_covers_the_last_30_days_newest_first_with_a_role_and_no_name()
    {
        var s = await Seed();
        var now = DateTimeOffset.UtcNow;
        await InDb(async db =>
        {
            AttendanceEvent Event(AttendanceType type, DateTimeOffset at) => new()
            {
                Id = Guid.NewGuid(), ChildId = s.Child.Id, Type = type, OccurredAt = at, ReceivedAt = now,
                RecordedByUserId = s.Teacher.Id, DeviceId = "phone-1",
            };
            db.AddRange(Event(AttendanceType.CheckIn, now.AddDays(-2)), Event(AttendanceType.CheckOut, now.AddDays(-1)),
                        Event(AttendanceType.CheckIn, now.AddDays(-31)));
            return await db.SaveChangesAsync();
        });

        var response = await Get(s.Parent, s.Child.Id);
        var child = await response.Content.ReadFromJsonAsync<ChildDetailResponse>();

        Assert.Equal(["CheckOut", "CheckIn"], child!.Attendance.Select(a => a.Type));
        Assert.All(child.Attendance, a => Assert.Equal("Practitioner", a.RecordedBy));
        Assert.All(child.Attendance, a => Assert.Equal(TimeSpan.Zero, a.OccurredAt.Offset));
        Assert.DoesNotContain(s.Teacher.Id.ToString(), await response.Content.ReadAsStringAsync());
    }

    // Gives the child one unpaid fee and one check-in
    private Task<int> AddFeeAndCheckIn(Seeded s) => InDb(async db =>
    {
        db.Add(new FeeCharge
        {
            Id = Guid.NewGuid(), ChildId = s.Child.Id, AmountCents = 35000,
            Description = "School fees", DueDate = new DateOnly(2026, 1, 1),
        });
        db.Add(new AttendanceEvent
        {
            Id = Guid.NewGuid(), ChildId = s.Child.Id, Type = AttendanceType.CheckIn,
            OccurredAt = DateTimeOffset.UtcNow.AddHours(-1), ReceivedAt = DateTimeOffset.UtcNow,
            RecordedByUserId = s.Teacher.Id, DeviceId = "phone-1",
        });
        return await db.SaveChangesAsync();
    });

    [Fact]
    public async Task A_teacher_sees_attendance_but_no_fees()
    {
        var s = await Seed();
        await AddFeeAndCheckIn(s);

        var child = await (await Get(s.Teacher, s.Child.Id)).Content.ReadFromJsonAsync<ChildDetailResponse>();

        Assert.Single(child!.Attendance);
        Assert.Null(child.Fees);
        Assert.Null(child.FeesOwedCents);
    }

    [Fact]
    public async Task An_admin_at_the_childs_centre_sees_the_fees()
    {
        var s = await Seed();
        await AddFeeAndCheckIn(s);
        await InDb(async db =>
        {
            db.Add(new Membership { Id = Guid.NewGuid(), UserId = s.Stranger.Id, CentreId = s.Centre.Id, Role = Role.Admin });
            return await db.SaveChangesAsync();
        });

        var child = await (await Get(s.Stranger, s.Child.Id)).Content.ReadFromJsonAsync<ChildDetailResponse>();

        Assert.Equal(35000, child!.FeesOwedCents);
        Assert.Single(child.Fees!);
        Assert.Single(child.Attendance);
    }

    [Fact]
    public async Task Anyone_else_gets_404()
    {
        var s = await Seed();
        var other = await Seed();

        Assert.Equal(HttpStatusCode.NotFound, (await Get(s.Stranger, s.Child.Id)).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await Get(other.Parent, s.Child.Id)).StatusCode);   // another family
        Assert.Equal(HttpStatusCode.NotFound, (await Get(other.Teacher, s.Child.Id)).StatusCode);  // another crèche
        Assert.Equal(HttpStatusCode.NotFound, (await Get(s.Parent, Guid.NewGuid())).StatusCode);   // no such child
    }
}
