using System.ComponentModel;
using Kito.Application.Contracts;
using Kito.Application.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Kito.Api.Controllers;

/// <summary>The record that a child was handed over with a pickup code.</summary>
[ApiController]
[Description("Teachers upload who was collected. A pickup code can only ever be used once.")]
[Authorize]
[Route("api/v1/releases")]
public class ReleasesController(ReleaseService releaseService) : KitoController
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
    public async Task<IActionResult> Post(List<ReleaseDto> releases, CancellationToken ct) =>
        Respond(await releaseService.UploadAsync(FirebaseUid, releases, ct));
}