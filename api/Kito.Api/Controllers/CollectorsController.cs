using System.ComponentModel;
using System.Net.Mail;
using Kito.Api.Common;
using Kito.Api.Contracts;
using Kito.Api.Data;
using Kito.Api.Domain;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.RateLimiting;
using Microsoft.EntityFrameworkCore;

namespace Kito.Api.Controllers;

/// <summary>The people a parent trusts to collect their children.</summary>
[ApiController]
[Description("Parents add and remove collectors. Invited Kito users accept or decline.")]
[Authorize]
public class CollectorsController(KitoDbContext db, TimeProvider clock) : ControllerBase
{
    /// <summary>List my collectors (parent)</summary>
    /// <response code="200">Your collectors. Removed ones are left out.</response>
    /// <response code="401">No token, or the token is invalid or expired.</response>
    /// <response code="404">You have no Kito account yet.</response>
    [HttpGet("api/v1/collectors")]
    [ProducesResponseType<List<MyCollector>>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Mine(CancellationToken ct)
    {
        var user = await db.CurrentUserAsync(User, ct);
        if (user is null) return NotFound();

        var collectors = await db.Collectors
            .Where(c => c.ParentUserId == user.Id && c.RemovedAt == null)
            .OrderBy(c => c.FirstName).ThenBy(c => c.LastName)
            .Select(c => new MyCollector(c.Id, c.FirstName, c.LastName, c.Status.ToString()))
            .ToListAsync(ct);

        return Ok(collectors);
    }

    /// <summary>Look up a Kito user (parent)</summary>
    /// <remarks>Exact match on a whole email or App ID. Only people with a verified email can be found. Limited to 10 calls a minute per user.</remarks>
    /// <response code="200">"found" says whether there was a match.</response>
    /// <response code="401">No token, or the token is invalid or expired.</response>
    /// <response code="404">You are not a parent.</response>
    /// <response code="429">Too many lookups. Wait a minute.</response>
    [HttpPost("api/v1/collectors/lookup")]
    [EnableRateLimiting(RateLimits.CollectorLookup)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status429TooManyRequests)]
    [ProducesResponseType<CollectorLookupResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Lookup(CollectorLookupRequest req, CancellationToken ct)
    {
        var parent = await CurrentParentAsync(ct);
        if (parent is null) return NotFound();

        var found = await FindVerifiedUserAsync(req.Query, parent.Id, ct);
        return Ok(new CollectorLookupResponse(found is not null, found?.DisplayName, found?.AppId));
    }

    /// <summary>Add a collector (parent)</summary>
    /// <remarks>
    /// Send `appIdOrEmail` for a Kito user: they must accept (status Pending).
    /// Or send `firstName`, `lastName` and `email` for someone without an account (status EmailOnly).
    ///
    /// Safe to repeat: adding the same person again returns the one you already have.
    /// </remarks>
    /// <response code="200">The collector.</response>
    /// <response code="400">Send one of the two forms, with a valid email.</response>
    /// <response code="401">No token, or the token is invalid or expired.</response>
    /// <response code="404">You are not a parent, or no verified Kito user matches.</response>
    [HttpPost("api/v1/collectors")]
    [ProducesResponseType<MyCollector>(StatusCodes.Status200OK)]
    [ProducesResponseType<ValidationProblemDetails>(StatusCodes.Status400BadRequest)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Add(CreateCollectorRequest req, CancellationToken ct)
    {
        var parent = await CurrentParentAsync(ct);
        if (parent is null) return NotFound();

        var appIdOrEmail = req.AppIdOrEmail?.Trim();
        var firstName = req.FirstName?.Trim();
        var lastName = req.LastName?.Trim();
        var email = req.Email?.Trim().ToLowerInvariant();

        var isKitoUser = !string.IsNullOrEmpty(appIdOrEmail);
        var hasDetails = !string.IsNullOrEmpty(firstName) || !string.IsNullOrEmpty(lastName) || !string.IsNullOrEmpty(email);
        if (isKitoUser == hasDetails)
            return ValidationProblem(detail: "Send either appIdOrEmail, or firstName, lastName and email.");

        var mine = db.Collectors.Where(c => c.ParentUserId == parent.Id && c.RemovedAt == null);
        Collector collector;

        // The unique indexes stop duplicates, even if the phone sends this twice at once
        if (isKitoUser)
        {
            var target = await FindVerifiedUserAsync(appIdOrEmail!, parent.Id, ct);
            if (target is null) return NotFound();

            // "Thandi Mokoena" becomes first name "Thandi", last name "Mokoena"
            var names = target.DisplayName.Split(' ', 2, StringSplitOptions.RemoveEmptyEntries);
            await db.Database.ExecuteSqlInterpolatedAsync($"""
                INSERT INTO "Collectors"
                    ("Id", "ParentUserId", "CollectorUserId", "FirstName", "LastName", "Status", "CreatedAt")
                VALUES ({Guid.NewGuid()}, {parent.Id}, {target.Id}, {names[0]}, {(names.Length > 1 ? names[1] : "")},
                        {nameof(CollectorStatus.Pending)}, {clock.GetUtcNow()})
                ON CONFLICT DO NOTHING
                """, ct);
            collector = await mine.SingleAsync(c => c.CollectorUserId == target.Id, ct);
        }
        else
        {
            if (firstName is not { Length: > 0 and <= 100 } || lastName is not { Length: > 0 and <= 100 })
                return ValidationProblem(detail: "First and last name must be 1 to 100 characters.");
            if (!MailAddress.TryCreate(email, out var address) || address.Address != email)
                return ValidationProblem(detail: "That email address is not valid.");

            await db.Database.ExecuteSqlInterpolatedAsync($"""
                INSERT INTO "Collectors"
                    ("Id", "ParentUserId", "FirstName", "LastName", "Email", "Status", "CreatedAt")
                VALUES ({Guid.NewGuid()}, {parent.Id}, {firstName}, {lastName}, {email},
                        {nameof(CollectorStatus.EmailOnly)}, {clock.GetUtcNow()})
                ON CONFLICT DO NOTHING
                """, ct);
            collector = await mine.SingleAsync(c => c.Email == email, ct);
        }

        return Ok(new MyCollector(collector.Id, collector.FirstName, collector.LastName, collector.Status.ToString()));
    }

    /// <summary>Remove a collector (parent)</summary>
    /// <remarks>
    /// Their unused pickup codes are cancelled too. Removing twice is fine.
    ///
    /// A teacher's phone only learns about this at its next sync (see docs/decisions/0004).
    /// </remarks>
    /// <response code="204">Removed.</response>
    /// <response code="401">No token, or the token is invalid or expired.</response>
    /// <response code="404">No such collector of yours.</response>
    [HttpDelete("api/v1/collectors/{id:guid}")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Remove(Guid id, CancellationToken ct)
    {
        var user = await db.CurrentUserAsync(User, ct);
        if (user is null) return NotFound();

        var collector = await db.Collectors.SingleOrDefaultAsync(c => c.Id == id && c.ParentUserId == user.Id, ct);
        if (collector is null) return NotFound();

        var now = clock.GetUtcNow();
        // We keep the row, so we can still see who was allowed to collect in the past
        collector.RemovedAt ??= now;

        // Cancel their codes that could still be used. Used codes stay as they are.
        var codes = await db.PickupCodes
            .Where(p => p.CollectorId == id && p.CancelledAt == null && p.ValidUntil > now
                        && !db.Releases.Any(r => r.PickupCodeId == p.Id))
            .ToListAsync(ct);
        foreach (var code in codes) code.CancelledAt = now;

        await db.SaveChangesAsync(ct); // one transaction: both happen, or neither
        return NoContent();
    }

    /// <summary>List requests sent to me</summary>
    /// <response code="200">Parents waiting for your answer.</response>
    /// <response code="401">No token, or the token is invalid or expired.</response>
    /// <response code="404">You have no Kito account yet.</response>
    [HttpGet("api/v1/collector-requests")]
    [ProducesResponseType<List<CollectorRequestResponse>>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Requests(CancellationToken ct)
    {
        var user = await db.CurrentUserAsync(User, ct);
        if (user is null) return NotFound();

        var requests = await db.Collectors
            .Where(c => c.CollectorUserId == user.Id && c.Status == CollectorStatus.Pending && c.RemovedAt == null)
            .OrderBy(c => c.CreatedAt)
            .Select(c => new CollectorRequestResponse(c.Id, c.ParentUser.DisplayName, c.CreatedAt))
            .ToListAsync(ct);

        return Ok(requests);
    }

    /// <summary>Accept a request</summary>
    /// <response code="204">Accepted. Accepting twice is fine.</response>
    /// <response code="401">No token, or the token is invalid or expired.</response>
    /// <response code="404">No such request for you.</response>
    /// <response code="409">You already declined it.</response>
    [HttpPost("api/v1/collector-requests/{id:guid}/accept")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict)]
    public Task<IActionResult> Accept(Guid id, CancellationToken ct) => Answer(id, CollectorStatus.Accepted, ct);

    /// <summary>Decline a request</summary>
    /// <response code="204">Declined. Declining twice is fine.</response>
    /// <response code="401">No token, or the token is invalid or expired.</response>
    /// <response code="404">No such request for you.</response>
    /// <response code="409">You already accepted it.</response>
    [HttpPost("api/v1/collector-requests/{id:guid}/decline")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict)]
    public Task<IActionResult> Decline(Guid id, CancellationToken ct) => Answer(id, CollectorStatus.Declined, ct);

    private async Task<IActionResult> Answer(Guid id, CollectorStatus answer, CancellationToken ct)
    {
        var user = await db.CurrentUserAsync(User, ct);
        if (user is null) return NotFound();

        // Only the invited person can answer
        var request = await db.Collectors.SingleOrDefaultAsync(c =>
            c.Id == id && c.CollectorUserId == user.Id && c.RemovedAt == null, ct);
        if (request is null) return NotFound();

        if (request.Status == answer) return NoContent();   // the phone sent it twice
        if (request.Status != CollectorStatus.Pending)
            return Problem(statusCode: 409, title: "Already answered",
                           detail: "You have already answered this request.");

        request.Status = answer;
        await db.SaveChangesAsync(ct);
        return NoContent();
    }

    // A "parent" here is anyone who has at least one child
    private async Task<User?> CurrentParentAsync(CancellationToken ct)
    {
        var user = await db.CurrentUserAsync(User, ct);
        if (user is null) return null;
        return await db.Guardians.AnyAsync(g => g.UserId == user.Id, ct) ? user : null;
    }

    // Exact match only. Unverified people and yourself count as "not found".
    private Task<User?> FindVerifiedUserAsync(string query, Guid myId, CancellationToken ct)
    {
        var q = query.Trim().ToLowerInvariant(); // emails and App IDs are saved in small letters
        return db.Users.SingleOrDefaultAsync(u =>
            u.Id != myId && u.EmailVerified && (u.Email == q || u.AppId == q), ct);
    }
}
