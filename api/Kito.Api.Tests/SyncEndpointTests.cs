using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using System.Text.Json.Serialization;
using Kito.Domain;
using Kito.Application.Contracts;
using Kito.Infrastructure.Persistence;
using Microsoft.Extensions.DependencyInjection;

public class SyncEndpointTests(KitoApiFactory factory) : IClassFixture<KitoApiFactory>
{
    // The API sends enums as words ("In"), so read them the same way
    private static readonly JsonSerializerOptions Json = new(JsonSerializerDefaults.Web)
        { Converters = { new JsonStringEnumConverter() } };

    private HttpClient As(string firebaseUid)
    {
        var c = factory.CreateClient();
        c.DefaultRequestHeaders.Add("X-Test-User", firebaseUid);
        return c;
    }

    private static string Url(Guid centreId) => $"/api/v1/centres/{centreId}/sync";

    private async Task<Seeded> Seed()
    {
        using var scope = factory.Services.CreateScope();
        return await TestData.SeedAsync(scope.ServiceProvider.GetRequiredService<KitoDbContext>());
    }

    private async Task Save(params object[] rows)
    {
        using var scope = factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<KitoDbContext>();
        db.AddRange(rows);
        await db.SaveChangesAsync();
    }

    private static Child ChildAt(Seeded s, string firstName) => new()
    {
        Id = Guid.NewGuid(), CentreId = s.Centre.Id, ClassGroupId = s.Child.ClassGroupId,
        FirstName = firstName, LastName = "Child",
    };

    private static AttendanceEvent Event(Seeded s, Guid childId, AttendanceType type, DateTimeOffset at) => new()
    {
        Id = Guid.NewGuid(), ChildId = childId, Type = type, OccurredAt = at, ReceivedAt = at,
        RecordedByUserId = s.Teacher.Id, DeviceId = "test-phone",
    };

    [Fact]
    public async Task Each_childs_status_comes_from_todays_events_only()
    {
        var s = await Seed();
        var here = ChildAt(s, "Here");
        var gone = ChildAt(s, "Gone");
        // Midnight in South Africa, which is 22:00 the day before in UTC
        var midnight = SaTime.ToUtc(SaTime.Today(TimeProvider.System), TimeOnly.MinValue);
        await Save(here, gone,
            // s.Child was only checked in yesterday, one minute before midnight
            Event(s, s.Child.Id, AttendanceType.CheckIn, midnight.AddMinutes(-1)),
            Event(s, here.Id, AttendanceType.CheckIn, midnight.AddMinutes(1)),
            Event(s, gone.Id, AttendanceType.CheckOut, midnight.AddMinutes(2)),
            Event(s, gone.Id, AttendanceType.CheckIn, midnight.AddMinutes(1)));

        var sync = await As(s.Teacher.FirebaseUid).GetFromJsonAsync<CentreSyncResponse>(Url(s.Centre.Id), Json);

        var byId = sync!.Children.ToDictionary(c => c.Id);
        Assert.Equal(3, byId.Count);
        Assert.Equal(TodayStatus.NotHere, byId[s.Child.Id].TodayStatus);
        Assert.Null(byId[s.Child.Id].LastEventAt);
        Assert.Equal(TodayStatus.In, byId[here.Id].TodayStatus);
        Assert.Equal(TodayStatus.GoneHome, byId[gone.Id].TodayStatus);
        Assert.Equal("Sunflowers", byId[here.Id].ClassName);
    }

    [Fact]
    public async Task A_release_today_with_no_check_out_shows_GoneHome()
    {
        var s = await Seed();
        var midnight = SaTime.ToUtc(SaTime.Today(TimeProvider.System), TimeOnly.MinValue);
        var code = new PickupCode
        {
            Id = Guid.NewGuid(), ChildId = s.Child.Id, CentreId = s.Centre.Id, CollectorName = "Test Collector",
            BackupCode = "KT-" + Guid.NewGuid().ToString("N")[..6].ToUpper(),
            ValidFrom = midnight, ValidUntil = midnight.AddDays(1),
            CreatedByUserId = s.Parent.Id, CreatedAt = midnight,
        };
        var releasedAt = midnight.AddMinutes(2);
        await Save(code,
            Event(s, s.Child.Id, AttendanceType.CheckIn, midnight.AddMinutes(1)),
            new Release
            {
                Id = Guid.NewGuid(), PickupCodeId = code.Id, ChildId = s.Child.Id,
                PractitionerUserId = s.Teacher.Id, ReleasedAt = releasedAt, ReceivedAt = releasedAt,
                DeviceId = "test-phone",
            });

        var sync = await As(s.Teacher.FirebaseUid).GetFromJsonAsync<CentreSyncResponse>(Url(s.Centre.Id), Json);

        var child = Assert.Single(sync!.Children);
        Assert.Equal(TodayStatus.GoneHome, child.TodayStatus);
        // Postgres keeps microseconds, so allow a tiny difference
        Assert.Equal(releasedAt, child.LastEventAt!.Value, TimeSpan.FromMilliseconds(1));
    }

    [Fact]
    public async Task A_parent_sees_when_their_child_arrived_and_left_today()
    {
        var s = await Seed();
        var midnight = SaTime.ToUtc(SaTime.Today(TimeProvider.System), TimeOnly.MinValue);
        async Task<MyChild> MyChildNow() => Assert.Single(
            (await As(s.Parent.FirebaseUid).GetFromJsonAsync<MeResponse>("/api/v1/me"))!.Children);

        await Save(Event(s, s.Child.Id, AttendanceType.CheckIn, midnight.AddMinutes(-1))); // yesterday
        Assert.Null((await MyChildNow()).CheckedInAt);

        await Save(Event(s, s.Child.Id, AttendanceType.CheckIn, midnight.AddMinutes(1)));
        var here = await MyChildNow();
        Assert.Equal(midnight.AddMinutes(1), here.CheckedInAt);
        Assert.Null(here.CheckedOutAt);

        await Save(Event(s, s.Child.Id, AttendanceType.CheckOut, midnight.AddMinutes(2)));
        Assert.Equal(midnight.AddMinutes(2), (await MyChildNow()).CheckedOutAt);

        // Came back: here again, so no longer checked out
        await Save(Event(s, s.Child.Id, AttendanceType.CheckIn, midnight.AddMinutes(3)));
        var back = await MyChildNow();
        Assert.Equal(midnight.AddMinutes(3), back.CheckedInAt);
        Assert.Null(back.CheckedOutAt);
    }

    [Fact]
    public async Task Only_cancelled_codes_that_are_still_valid_are_listed()
    {
        var s = await Seed();
        PickupCode Code(int validHours, bool cancelled) => new()
        {
            Id = Guid.NewGuid(), ChildId = s.Child.Id, CentreId = s.Centre.Id, CollectorName = "Test Collector",
            BackupCode = "KT-" + Guid.NewGuid().ToString("N")[..6].ToUpper(),
            ValidFrom = DateTimeOffset.UtcNow.AddHours(-5), ValidUntil = DateTimeOffset.UtcNow.AddHours(validHours),
            CreatedByUserId = s.Parent.Id, CreatedAt = DateTimeOffset.UtcNow,
            CancelledAt = cancelled ? DateTimeOffset.UtcNow : null,
        };
        var cancelledCode = Code(2, cancelled: true);
        await Save(cancelledCode, Code(-1, cancelled: true), Code(2, cancelled: false));

        var sync = await As(s.Teacher.FirebaseUid).GetFromJsonAsync<CentreSyncResponse>(Url(s.Centre.Id), Json);

        Assert.Equal([cancelledCode.Id], sync!.CancelledPickupCodeIds);
    }

    [Fact]
    public async Task Children_in_every_class_are_listed()
    {
        var s = await Seed();
        var butterflies = new ClassGroup { Id = Guid.NewGuid(), CentreId = s.Centre.Id, Name = "Butterflies" };
        var other = ChildAt(s, "Other");
        other.ClassGroupId = butterflies.Id;
        await Save(butterflies, other);

        var sync = await As(s.Teacher.FirebaseUid).GetFromJsonAsync<CentreSyncResponse>(Url(s.Centre.Id), Json);

        Assert.Equal(
            [(s.Child.Id, "Sunflowers"), (other.Id, "Butterflies")],
            sync!.Children.Select(c => (c.Id, c.ClassName)).OrderBy(c => c.ClassName == "Butterflies"));
    }

    [Fact]
    public async Task A_parent_a_stranger_and_another_centres_teacher_all_get_404()
    {
        var mine = await Seed();
        var other = await Seed(); // a second crèche with its own teacher

        foreach (var uid in new[] { mine.Parent.FirebaseUid, mine.Stranger.FirebaseUid, other.Teacher.FirebaseUid })
        {
            var response = await As(uid).GetAsync(Url(mine.Centre.Id));
            Assert.Equal(HttpStatusCode.NotFound, response.StatusCode);
        }
    }
}
