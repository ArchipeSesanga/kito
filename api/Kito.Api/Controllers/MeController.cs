using System.ComponentModel;
using System.Security.Claims;
using System.Text.RegularExpressions;
using Kito.Api.Contracts;
using Kito.Api.Data;
using Kito.Api.Domain;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace Kito.Api.Controllers;

/// <summary>The logged-in person's own account.</summary>
[ApiController]
[Description("Your own account: create it on first login, then read your profile.")]
[Authorize]
[Route("api/v1/me")]
public partial class MeController(KitoDbContext db) : ControllerBase
{
    /// <summary>Get my profile</summary>
    /// <remarks>Returns who you are, plus your centres, children and collectors.</remarks>
    /// <response code="200">Your profile.</response>
    /// <response code="401">No token, or the token is invalid or expired.</response>
    /// <response code="404">You are logged in but have no Kito account yet. Call POST /api/v1/me.</response>
    [HttpGet]
    [ProducesResponseType<MeResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Get(CancellationToken ct)
    {
        var user = await db.CurrentUserAsync(User, ct);
        if (user is null) return NotFound();

        return Ok(await Profile(user, ct));
    }

    /// <summary>Create my account (first login)</summary>
    /// <remarks>
    /// Safe to call again: if you already have an account you get your profile back.
    /// Your name and App ID don't change, but "email verified" is refreshed from the token.
    /// Call this again (with a fresh token) after you verify your email.
    ///
    /// Your email is read from the Firebase token, not from the body.
    /// The App ID is saved in small letters and must be 3 to 30 letters or numbers.
    /// </remarks>
    /// <param name="req">The name and App ID you want.</param>
    /// <response code="200">Your profile (new or existing).</response>
    /// <response code="400">Bad name or App ID, or your login has no email.</response>
    /// <response code="401">No token, or the token is invalid or expired.</response>
    /// <response code="409">The App ID or email belongs to another account. The "title" field says which.</response>
    [HttpPost]
    [ProducesResponseType<MeResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ValidationProblemDetails>(StatusCodes.Status400BadRequest)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict)]
    public async Task<IActionResult> Post(CreateMeRequest req, CancellationToken ct)
    {
        // All of these come from the checked Firebase token, never from the body.
        // ASP.NET renames the token's "email" claim to ClaimTypes.Email, so look for both names.
        var uid = User.FindFirstValue("user_id");
        var email = (User.FindFirstValue(ClaimTypes.Email) ?? User.FindFirstValue("email"))?.ToLowerInvariant();
        var verified = string.Equals(User.FindFirstValue("email_verified"), "true", StringComparison.OrdinalIgnoreCase);

        // Already have an account? Then only refresh "email verified".
        var existing = await db.CurrentUserAsync(User, ct);
        if (existing is not null)
        {
            // The token speaks about ITS email, so it only counts if we saved that same email
            existing.EmailVerified = verified && email == existing.Email;
            await db.SaveChangesAsync(ct);
            return Ok(await Profile(existing, ct));
        }

        if (uid is null || email is null)
            return ValidationProblem(detail: "Your login has no email address. Sign in with email.");

        var displayName = req.DisplayName.Trim();
        var appId = req.AppId.Trim().ToLowerInvariant(); // so "Thandi1" and "thandi1" are the same ID
        if (displayName.Length is 0 or > 100)
            return ValidationProblem(detail: "Your name must be 1 to 100 characters.");
        if (!AppIdRule().IsMatch(appId))
            return ValidationProblem(detail: "Your App ID must be 3 to 30 letters or numbers.");

        // If two requests arrive together, the database keeps one and skips the other
        await db.Database.ExecuteSqlInterpolatedAsync($"""
            INSERT INTO "Users" ("Id", "FirebaseUid", "Email", "EmailVerified", "DisplayName", "AppId")
            VALUES ({Guid.NewGuid()}, {uid}, {email}, {verified}, {displayName}, {appId})
            ON CONFLICT DO NOTHING
            """, ct);

        var user = await db.CurrentUserAsync(User, ct);
        if (user is not null) return Ok(await Profile(user, ct));

        // Nothing was saved for me, so someone else has this App ID or email
        if (await db.Users.AnyAsync(u => u.AppId == appId, ct))
            return Problem(statusCode: 409, title: "App ID is taken", detail: "Choose a different App ID.");

        return Problem(statusCode: 409, title: "Email already in use",
                       detail: "Another Kito account uses this email.");
    }

    // Builds the profile that both GET and POST return
    private async Task<MeResponse> Profile(User user, CancellationToken ct)
    {
        var memberships = await db.Memberships.Where(m => m.UserId == user.Id)
            .Select(m => new MyMembership(m.CentreId, m.Centre.Name, m.Role.ToString())).ToListAsync(ct);
        var children = await db.Guardians.Where(g => g.UserId == user.Id)
            .Select(g => new MyChild(g.Child.Id, g.Child.FirstName, g.Child.CentreId)).ToListAsync(ct);
        var collectors = await db.Collectors.Where(c => c.ParentUserId == user.Id && c.RemovedAt == null)
            .Select(c => new MyCollector(c.Id, c.FirstName, c.LastName, c.Status.ToString())).ToListAsync(ct);

        return new MeResponse(user.Id, user.DisplayName, user.AppId, memberships, children, collectors);
    }

    // Small letters and numbers only, like "myrsa101"
    [GeneratedRegex("^[a-z0-9]{3,30}$")]
    private static partial Regex AppIdRule();
}
