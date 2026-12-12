using System.ComponentModel;
using Kito.Api.Contracts;
using Kito.Api.Data;
using Kito.Api.Domain;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace Kito.Api.Controllers;

/// <summary>The record that a child was handed over with a pickup code.</summary>
[ApiController]
[Description("Teachers upload who was collected. A pickup code can only ever be used once.")]
[Authorize]
[Route("api/v1/releases")]
public class ReleasesController(KitoDbContext db, TimeProvider clock, ILogger<ReleasesController> log) : ControllerBase
{
    /// <summary>Upload releases (teacher)</summary>
    /// <remarks>
    /// The teacher's phone sends the hand-overs waiting in its outbox. Sending the same list again is safe.
    ///
    /// The answer has one result per release:
    /// - `Saved`: stored now.
    /// - `AlreadySaved`: you sent this one before.
    /// - `CodeAlreadyUsed`: another release used this code first. This one is **not** stored.
    ///
    /// A cancelled code is still stored (the child has already left) and flagged with `codeWasCancelled`.
    ///
    /// Releases are handled one by one. If one has an unknown code the call stops with 404:
    /// the ones before it stay saved, the ones after it are not looked at.
    /// </remarks>
    /// <param name="releases">The releases waiting on the phone.</param>
    /// <response code="200">One result per release, in the order sent.</response>
    /// <response code="400">The body is not in the expected shape.</response>
    /// <response code="401">No token, or the token is invalid or expired.</response>
    /// <response code="404">You have no account, or a code is not from a centre where you teach.</response>
    [HttpPost]
    [ProducesResponseType<List<ReleaseResult>>(StatusCodes.Status200OK)]
    [ProducesResponseType<ValidationProblemDetails>(StatusCodes.Status400BadRequest)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Post(List<ReleaseDto> releases, CancellationToken ct)
    {
        var user = await db.CurrentUserAsync(User, ct);
        if (user is null) return NotFound();

        var results = new List<ReleaseResult>();
        foreach (var r in releases)
        {
            // The code must exist AND be for a centre where this teacher works (else 404)
            var code = await db.PickupCodes.SingleOrDefaultAsync(p =>
                p.Id == r.PickupCodeId &&
                db.Memberships.Any(m => m.UserId == user.Id && m.CentreId == p.CentreId
                                        && m.Role == Role.Practitioner), ct);
            if (code is null) return NotFound();

            var cancelled = code.CancelledAt is not null;

            // Try to save. The database skips it if:
            //  - this release id is already saved (same upload sent again), or
            //  - this code already has a release (someone else used it first)
            var inserted = await db.Database.ExecuteSqlInterpolatedAsync($"""
                INSERT INTO "Releases"
                    ("Id", "PickupCodeId", "ChildId", "PractitionerUserId", "ReleasedAt", "ReceivedAt",
                     "VerifiedOffline", "IdChecked", "DeviceId", "CodeWasCancelled")
                VALUES ({r.Id}, {code.Id}, {code.ChildId}, {user.Id}, {r.ReleasedAt.ToUniversalTime()},
                        {clock.GetUtcNow()}, {r.VerifiedOffline}, {r.IdChecked}, {r.DeviceId}, {cancelled})
                ON CONFLICT DO NOTHING
                """, ct);

            if (inserted == 1)
            {
                if (cancelled)
                    // ids only in logs, never names (POPIA)
                    log.LogWarning("Cancelled pickup code {CodeId} was used for release {ReleaseId}", code.Id, r.Id);
                results.Add(new ReleaseResult(r.Id, ReleaseOutcome.Saved, cancelled));
            }
            else
            {
                // Not saved: was it our own copy, or did someone else use the code first?
                var ours = await db.Releases.AnyAsync(x => x.Id == r.Id, ct);
                results.Add(new ReleaseResult(r.Id,
                    ours ? ReleaseOutcome.AlreadySaved : ReleaseOutcome.CodeAlreadyUsed, cancelled));
                if (!ours)
                    log.LogWarning("Pickup code {CodeId} used twice; second release {ReleaseId} refused", code.Id, r.Id);
            }
        }

        return Ok(results);
    }
}