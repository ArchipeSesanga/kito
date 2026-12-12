using System.Security.Claims;
using System.Text.RegularExpressions;
using Kito.Api.Contracts;
using Kito.Api.Data;
using Kito.Api.Domain;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace Kito.Api.Controllers;

[ApiController]
[Authorize]
[Route("api/v1/me")]
public partial class MeController(KitoDbContext db) : ControllerBase
{
    // Who am I, and which centres and children do I have?
    [HttpGet]
    public async Task<IActionResult> Get(CancellationToken ct)
    {
        var user = await db.CurrentUserAsync(User, ct);
        if (user is null) return NotFound();

        return Ok(await Profile(user, ct));
    }

    // First login: create my account. Calling it again just returns my profile.
    [HttpPost]
    public async Task<IActionResult> Post(CreateMeRequest req, CancellationToken ct)
    {
        // Already have an account? Then there is nothing to create.
        var existing = await db.CurrentUserAsync(User, ct);
        if (existing is not null) return Ok(await Profile(existing, ct));

        // Both of these come from the checked Firebase token, never from the body.
        // ASP.NET renames the token's "email" claim to ClaimTypes.Email, so look for both names.
        var uid = User.FindFirstValue("user_id");
        var email = (User.FindFirstValue(ClaimTypes.Email) ?? User.FindFirstValue("email"))?.ToLowerInvariant();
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
            INSERT INTO "Users" ("Id", "FirebaseUid", "Email", "DisplayName", "AppId")
            VALUES ({Guid.NewGuid()}, {uid}, {email}, {displayName}, {appId})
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

    private async Task<MeResponse> Profile(User user, CancellationToken ct)
    {
        var memberships = await db.Memberships.Where(m => m.UserId == user.Id)
            .Select(m => new MyMembership(m.CentreId, m.Centre.Name, m.Role.ToString())).ToListAsync(ct);
        var children = await db.Guardians.Where(g => g.UserId == user.Id)
            .Select(g => new MyChild(g.Child.Id, g.Child.FirstName, g.Child.CentreId)).ToListAsync(ct);
        var collectors = await db.Collectors.Where(c => c.ParentUserId == user.Id)
            .Select(c => new MyCollector(c.Id, c.FirstName, c.LastName, c.Status.ToString())).ToListAsync(ct);

        return new MeResponse(user.Id, user.DisplayName, user.AppId, memberships, children, collectors);
    }

    // Small letters and numbers only, like "myrsa101"
    [GeneratedRegex("^[a-z0-9]{3,30}$")]
    private static partial Regex AppIdRule();
}
