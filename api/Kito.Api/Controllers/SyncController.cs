using System.ComponentModel;
using Kito.Api.Common;
using Kito.Api.Contracts;
using Kito.Api.Data;
using Kito.Api.Domain;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace Kito.Api.Controllers;

/// <summary>The offline download for a teacher's phone.</summary>
[ApiController]
[Description("One download with everything a teacher's phone needs to work without signal.")]
[Authorize]
[Route("api/v1/centres/{centreId:guid}/sync")]
public class SyncController(KitoDbContext db, TimeProvider clock) : ControllerBase
{
    /// <summary>Download the centre for offline use (teacher)</summary>
    /// <remarks>
    /// Returns every child at the centre with their status today, and the cancelled pickup codes.
    ///
    /// "Today" is the South African day, midnight to midnight.
    /// </remarks>
    /// <param name="centreId">The centre you teach at.</param>
    /// <response code="200">The data to store on the phone.</response>
    /// <response code="401">No token, or the token is invalid or expired.</response>
    /// <response code="404">You are not a teacher at this centre.</response>
    [HttpGet]
    [ProducesResponseType<CentreSyncResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Get(Guid centreId, CancellationToken ct)
    {
        var user = await db.CurrentUserAsync(User, ct);
        if (user is null) return NotFound();

        // Only a teacher at THIS centre. Anyone else gets 404, never 403.
        var worksHere = await db.Memberships.AnyAsync(m =>
            m.UserId == user.Id && m.CentreId == centreId && m.Role == Role.Practitioner, ct);
        if (!worksHere) return NotFound();

        var now = clock.GetUtcNow();

        // "Today" means the South African day, from midnight to midnight
        var today = SaTime.Today(clock);
        var dayStart = SaTime.ToUtc(today, TimeOnly.MinValue);
        var dayEnd = SaTime.ToUtc(today.AddDays(1), TimeOnly.MinValue);

        var children = await db.Children
            .Where(c => c.CentreId == centreId)
            .OrderBy(c => c.FirstName).ThenBy(c => c.LastName)
            .Select(c => new { c.Id, c.FirstName, c.LastName, c.ClassGroupId, ClassName = c.ClassGroup.Name })
            .ToListAsync(ct);

        // Today's check-ins and check-outs, oldest first
        var events = await db.AttendanceEvents
            .Where(e => e.Child.CentreId == centreId && e.OccurredAt >= dayStart && e.OccurredAt < dayEnd)
            .OrderBy(e => e.OccurredAt).ThenBy(e => e.ReceivedAt)
            .Select(e => new { e.ChildId, e.Type, e.OccurredAt })
            .ToListAsync(ct);

        // Keep only the newest event for each child
        var latest = events.GroupBy(e => e.ChildId).ToDictionary(g => g.Key, g => g.Last());

        var result = children.Select(c =>
        {
            var last = latest.GetValueOrDefault(c.Id);
            var status = last is null ? TodayStatus.NotHere
                       : last.Type == AttendanceType.CheckIn ? TodayStatus.In
                       : TodayStatus.GoneHome;
            return new SyncChild(c.Id, c.FirstName, c.LastName, c.ClassGroupId, c.ClassName,
                                 status, last?.OccurredAt);
        }).ToList();

        var cancelled = await db.CancelledCodeIds(centreId, now).ToListAsync(ct);

        return Ok(new CentreSyncResponse(now, result, cancelled));
    }
}
