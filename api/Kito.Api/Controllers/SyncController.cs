using System.ComponentModel;
using Kito.Application.Contracts;
using Kito.Application.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Kito.Api.Controllers;

/// <summary>The offline download for a teacher's phone.</summary>
[ApiController]
[Description("One download with everything a teacher's phone needs to work without signal.")]
[Authorize]
[Route("api/v1/centres/{centreId:guid}/sync")]
public class SyncController(SyncService sync) : KitoController
{
    /// <summary>Download the centre for offline use (teacher)</summary>
    /// <remarks>
    /// Returns every child at the centre with their status today, and the cancelled pickup codes.
    ///
    /// "Today" is the South African day, midnight to midnight.
    /// A child is GoneHome after a check-out or a release.
    /// </remarks>
    /// <param name="centreId">The centre you teach at.</param>
    /// <response code="200">The data to store on the phone.</response>
    /// <response code="401">No token, or the token is invalid or expired.</response>
    /// <response code="404">You are not a teacher at this centre.</response>
    [HttpGet]
    [ProducesResponseType<CentreSyncResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Get(Guid centreId, CancellationToken ct) =>
        Respond(await sync.GetAsync(FirebaseUid, centreId, ct));
}
