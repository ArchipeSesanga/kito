using System.ComponentModel;
using Kito.Application.Common;
using Kito.Application.Contracts;
using Kito.Application.Services;
using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Kito.Api.Controllers;

/// <summary>The logged-in person's own account.</summary>
[ApiController]
[Description("Your own account: create it on first login, then read your profile.")]
[Authorize]
[Route("api/v1/me")]
public class MeController(MeService me) : KitoController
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
    public async Task<IActionResult> Get(CancellationToken ct) =>
        Respond(await me.GetAsync(FirebaseUid, ct));

    /// <summary>Create my account (first login)</summary>
    /// <remarks>
    /// Safe to call again: if you already have an account you get your profile back.
    /// Your name and App ID don't change, but "email verified" is refreshed from the token.
    /// Call this again (with a fresh token) after you verify your email.
    ///
    /// A new account belongs to no centre. A crèche links you later, using your App ID.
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
        // ASP.NET renames the token's "email" claim to ClaimTypes.Email, so look for both names
        var login = new Login(
            FirebaseUid,
            User.FindFirstValue(ClaimTypes.Email) ?? User.FindFirstValue("email"),
            string.Equals(User.FindFirstValue("email_verified"), "true", StringComparison.OrdinalIgnoreCase));

        return Respond(await me.RegisterAsync(login, req, ct));
    }
}
