using System.Net.Http.Json;
using Kito.Infrastructure.Persistence;
using Kito.Domain;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;

public class AttendanceIdempotencyTests(KitoApiFactory factory) : IClassFixture<KitoApiFactory>
{
    [Fact]
    public async Task Same_check_in_sent_three_times_at_once_is_saved_once()
    {
        // Arrange: a centre, class, child and a teacher who works there
        using var scope = factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<KitoDbContext>();
        var centre = new Centre { Id = Guid.NewGuid(), Name = "Test Crèche" };
        var cls = new ClassGroup { Id = Guid.NewGuid(), CentreId = centre.Id, Name = "Sunflowers" };
        var child = new Child { Id = Guid.NewGuid(), CentreId = centre.Id, ClassGroupId = cls.Id,
                                FirstName = "Test", LastName = "Child" };
        var teacher = new User { Id = Guid.NewGuid(), FirebaseUid = "teacher-1",
                                 Email = "teacher@example.com", DisplayName = "Teacher", AppId = "teacher1" };
        db.AddRange(centre, cls, child, teacher,
            new Membership { Id = Guid.NewGuid(), UserId = teacher.Id, CentreId = centre.Id, Role = Role.Practitioner });
        await db.SaveChangesAsync();

        var client = factory.CreateClient();
        client.DefaultRequestHeaders.Add("X-Test-User", "teacher-1");
        var checkIn = new { id = Guid.NewGuid(), childId = child.Id, type = "CheckIn",
                            occurredAt = DateTimeOffset.UtcNow, deviceId = "phone-1" };

        // Act: the phone retries and sends the same check-in 3 times AT THE SAME TIME
        var responses = await Task.WhenAll(Enumerable.Range(0, 3).Select(_ =>
            client.PostAsJsonAsync("/api/v1/attendance-events", new[] { checkIn })));

        // Assert: all 3 calls are OK, but only ONE row is saved
        Assert.All(responses, r => r.EnsureSuccessStatusCode());
        Assert.Equal(1, await db.AttendanceEvents.CountAsync(e => e.Id == checkIn.id));
    }
}