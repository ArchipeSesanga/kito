using System.ComponentModel;
using Kito.Api.Common;
using Kito.Api.Contracts;
using Kito.Api.Data;
using Kito.Api.Domain;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace Kito.Api.Controllers;

/// <summary>One child's details.</summary>
[ApiController]
[Description("A child's class and recent attendance. Parents and crèche admins also see fees.")]
[Authorize]
[Route("api/v1/children")]
public class ChildrenController(KitoDbContext db, TimeProvider clock) : ControllerBase
{
    /// <summary>Get a child's details (parent, teacher or admin)</summary>
    /// <remarks>
    /// Attendance covers today and the 29 days before it, in South African days.
    ///
    /// Parents and admins also get the fees. For teachers, `fees` and `feesOwedCents` are null.
    /// </remarks>
    /// <param name="id">The child.</param>
    /// <response code="200">The child and their recent attendance, plus fees if you may see them.</response>
    /// <response code="401">No token, or the token is invalid or expired.</response>
    /// <response code="404">No such child, or you are not their parent, or a teacher or admin at their crèche.</response>
    [HttpGet("{id:guid}")]
    [ProducesResponseType<ChildDetailResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Get(Guid id, CancellationToken ct)
    {
        var user = await db.CurrentUserAsync(User, ct);
        if (user is null) return NotFound();

        var child = await db.Children
            .Where(c => c.Id == id)
            .Select(c => new
            {
                c.CentreId, c.FirstName, c.LastName,
                CentreName = c.Centre.Name, ClassName = c.ClassGroup.Name,
            })
            .SingleOrDefaultAsync(ct);
        if (child is null) return NotFound();

        // How is this user connected to the child?
        var isParent = await db.Guardians.AnyAsync(g => g.ChildId == id && g.UserId == user.Id, ct);
        var roles = await db.Memberships
            .Where(m => m.CentreId == child.CentreId && m.UserId == user.Id)
            .Select(m => m.Role)
            .ToListAsync(ct);

        // Not connected at all? Then act as if the child doesn't exist
        var isAdmin = roles.Contains(Role.Admin);
        if (!isParent && !isAdmin && !roles.Contains(Role.Practitioner)) return NotFound();

        // Money is private to the family and the crèche's admins. Teachers get null.
        List<ChildFee>? fees = null;
        long? owed = null;
        if (isParent || isAdmin)
        {
            fees = await db.FeeCharges
                .Where(f => f.ChildId == id)
                .OrderBy(f => f.DueDate)
                .Select(f => new ChildFee(f.Id, f.AmountCents, f.Description, f.DueDate, f.PaidAt))
                .ToListAsync(ct);
            owed = fees.Where(f => f.PaidAt == null).Sum(f => f.AmountCents);
        }

        // From midnight (South African time) 29 days ago until now
        var from = SaTime.ToUtc(SaTime.Today(clock).AddDays(-29), TimeOnly.MinValue);
        var events = await db.AttendanceEvents
            .Where(e => e.ChildId == id && e.OccurredAt >= from)
            .OrderByDescending(e => e.OccurredAt)
            .Select(e => new { e.Type, e.OccurredAt })
            .ToListAsync(ct);

        // Only teachers can upload attendance (see AttendanceEventsController), so that is the role
        var attendance = events
            .Select(e => new ChildAttendance(e.Type.ToString(), e.OccurredAt, nameof(Role.Practitioner)))
            .ToList();

        return Ok(new ChildDetailResponse(id, child.FirstName, child.LastName, child.CentreName,
                                          child.ClassName, owed, fees, attendance));
    }
}
