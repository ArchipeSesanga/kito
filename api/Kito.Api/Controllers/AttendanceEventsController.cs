using System.ComponentModel;
using Kito.Api.Data;
using Kito.Api.Domain;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Kito.Api.Contracts;

namespace Kito.Api.Controllers;

/// <summary>Children arriving and leaving.</summary>
[ApiController]
[Description("Teachers upload check-ins and check-outs, including ones recorded while offline.")]
[Route("api/v1/attendance-events")]
[Authorize]
public class AttendanceEventsController(KitoDbContext db, TimeProvider clock) : ControllerBase
{
    /// <summary>Upload check-ins and check-outs (teacher)</summary>
    /// <remarks>
    /// The phone sends the events waiting in its outbox. Sending the same one again is safe:
    /// the event id is made on the phone, and copies are ignored.
    ///
    /// All children are checked first. If any child is not at a centre where you teach,
    /// nothing is saved and you get 404.
    /// </remarks>
    /// <param name="events">The events waiting on the phone.</param>
    /// <response code="200">The ids the server now has. The phone can remove them from its outbox.</response>
    /// <response code="400">The body is not in the expected shape.</response>
    /// <response code="401">No token, or the token is invalid or expired.</response>
    /// <response code="404">You have no account, or one of the children is not yours to record.</response>
    [HttpPost]
    [ProducesResponseType<AttendanceUploadResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ValidationProblemDetails>(StatusCodes.Status400BadRequest)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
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

        return Ok(new AttendanceUploadResponse(events.Select(e => e.Id).ToList()));
    }
}