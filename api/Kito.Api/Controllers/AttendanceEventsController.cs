using Kito.Api.Data;
using Kito.Api.Domain;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Kito.Api.Contracts;

namespace Kito.Api.Controllers;

[ApiController]
[Route("api/v1/attendance-events")]
[Authorize]
public class AttendanceEventsController(KitoDbContext db, TimeProvider clock) : ControllerBase
{
    
    // The phone sends a list of check-ins/outs from its outbox.
    // Sending the same one again is safe: copies are ignored.
    [HttpPost]
    public async Task<IActionResult> Post(List<AttendanceEventDto> events, CancellationToken ct)
    {
        var uid = User.FindFirst("user_id")?.Value;
        var user = await db.Users.SingleOrDefaultAsync(u => u.FirebaseUid == uid, ct);
        if (user is null) return NotFound();

        // 1. Check the teacher works at each child's centre (404 if not, never 403)
        var childIds = events.Select(e => e.ChildId).Distinct().ToList();
        var allowed = await db.Children
            .Where(c => childIds.Contains(c.Id))
            .CountAsync(c => db.Memberships.Any(m =>
                m.UserId == user.Id && m.CentreId == c.CentreId && m.Role == Role.Practitioner), ct);
        if (allowed != childIds.Count) return NotFound();

        // 2. Save each event. If the id already exists, the database skips it.
        var now = clock.GetUtcNow();
        foreach (var e in events)
        {
            await db.Database.ExecuteSqlInterpolatedAsync($"""
                INSERT INTO "AttendanceEvents"
                    ("Id", "ChildId", "Type", "OccurredAt", "ReceivedAt", "RecordedByUserId", "DeviceId")
                VALUES ({e.Id}, {e.ChildId}, {e.Type.ToString()}, {e.OccurredAt.ToUniversalTime()},
                        {now}, {user.Id}, {e.DeviceId})
                ON CONFLICT ("Id") DO NOTHING
                """, ct);
        }

        return Ok(new { accepted = events.Select(e => e.Id) });
    }
}