using System.Security.Cryptography;
using Kito.Api.Common;
using Kito.Api.Contracts;
using Kito.Api.Data;
using Kito.Api.Domain;
using Kito.Api.PickupCodes;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace Kito.Api.Controllers;

[ApiController]
[Authorize]
public class PickupCodesController(KitoDbContext db, PickupCodeSigner signer, TimeProvider clock) : ControllerBase
{
    // 1. CREATE (parent)
    [HttpPost("api/v1/pickup-codes")]
    public async Task<IActionResult> Create(CreatePickupCodeRequest req, CancellationToken ct)
    {
        var user = await db.CurrentUserAsync(User, ct);
        if (user is null) return NotFound();

        // Only this child's parent can do this. Anyone else gets 404, never 403.
        var child = await db.Children.SingleOrDefaultAsync(c =>
            c.Id == req.ChildId && db.Guardians.Any(g => g.ChildId == c.Id && g.UserId == user.Id), ct);
        if (child is null) return NotFound();

        // Check the times make sense
        if (req.Until <= req.From)
            return ValidationProblem(detail: "The pickup window must end after it starts.");
        if (req.Date < SaTime.Today(clock))
            return ValidationProblem(detail: "The pickup date can't be in the past.");

        // Who collects? Either the parent, or one of THEIR collectors who said yes
        string collectorName;
        if (req.CollectorId is null)
        {
            collectorName = user.DisplayName;
        }
        else
        {
            var collector = await db.Collectors.SingleOrDefaultAsync(c =>
                c.Id == req.CollectorId && c.ParentUserId == user.Id, ct);
            if (collector is null) return NotFound();
            if (collector.Status is not (CollectorStatus.Accepted or CollectorStatus.EmailOnly))
                return Problem(statusCode: 409, title: "Collector has not accepted yet",
                               detail: "This person must accept the request before you can send them a code.");
            collectorName = $"{collector.FirstName} {collector.LastName}";
        }

        var code = new PickupCode
        {
            Id = Guid.NewGuid(),
            ChildId = child.Id,
            CentreId = child.CentreId,
            CollectorId = req.CollectorId,
            CollectorName = collectorName,
            BackupCode = NewBackupCode(),
            ValidFrom = SaTime.ToUtc(req.Date, req.From),
            ValidUntil = SaTime.ToUtc(req.Date, req.Until),
            CreatedByUserId = user.Id,
            CreatedAt = clock.GetUtcNow(),
        };
        db.PickupCodes.Add(code);
        await db.SaveChangesAsync(ct);

        return Ok(new PickupCodeResponse(code.Id, signer.Sign(code), code.BackupCode,
                                         code.CollectorName, code.ValidFrom, code.ValidUntil));
    }

    // 2. CANCEL (parent). Cancelling twice is fine: the answer is the same.
    [HttpPost("api/v1/pickup-codes/{id:guid}/cancel")]
    public async Task<IActionResult> Cancel(Guid id, CancellationToken ct)
    {
        var user = await db.CurrentUserAsync(User, ct);
        if (user is null) return NotFound();

        var code = await db.PickupCodes.SingleOrDefaultAsync(p =>
            p.Id == id && db.Guardians.Any(g => g.ChildId == p.ChildId && g.UserId == user.Id), ct);
        if (code is null) return NotFound();

        if (await db.Releases.AnyAsync(r => r.PickupCodeId == id, ct))
            return Problem(statusCode: 409, title: "Already used",
                           detail: "The child was already collected with this code.");

        code.CancelledAt ??= clock.GetUtcNow();
        await db.SaveChangesAsync(ct);
        return NoContent();
    }

    // 3. CANCELLED LIST (teacher's phone, at every sync)
    [HttpGet("api/v1/centres/{centreId:guid}/cancelled-pickup-codes")]
    public async Task<IActionResult> Cancelled(Guid centreId, CancellationToken ct)
    {
        var user = await db.CurrentUserAsync(User, ct);
        if (user is null) return NotFound();

        var worksHere = await db.Memberships.AnyAsync(m =>
            m.UserId == user.Id && m.CentreId == centreId && m.Role == Role.Practitioner, ct);
        if (!worksHere) return NotFound();

        var now = clock.GetUtcNow();
        // Only codes that could still be shown today matter
        var ids = await db.PickupCodes
            .Where(p => p.CentreId == centreId && p.CancelledAt != null && p.ValidUntil > now)
            .Select(p => p.Id)
            .ToListAsync(ct);

        return Ok(new CancelledCodesResponse(ids, now));
    }

    // Like "KT-4F7Q9X". No 0/O or 1/I, so it's easy to read out loud.
    private static string NewBackupCode()
    {
        const string letters = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
        return "KT-" + RandomNumberGenerator.GetString(letters, 6);
    }
}