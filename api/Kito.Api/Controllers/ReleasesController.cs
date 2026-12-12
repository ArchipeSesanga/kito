using Kito.Api.Contracts;
using Kito.Api.Data;
using Kito.Api.Domain;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace Kito.Api.Controllers;

[ApiController]
[Authorize]
[Route("api/v1/releases")]
public class ReleasesController(KitoDbContext db, TimeProvider clock, ILogger<ReleasesController> log) : ControllerBase
{
    [HttpPost]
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