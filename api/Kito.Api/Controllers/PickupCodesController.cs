using System.ComponentModel;
using Kito.Application.Contracts;
using Kito.Application.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Kito.Api.Controllers;

/// <summary>Codes a parent creates so their child can be collected.</summary>
[ApiController]
[Description("Parents create and cancel the codes used to collect a child. Collectors list theirs. Teachers download the cancelled ones.")]
[Authorize]
public class PickupCodesController(PickupCodeService pickupCodes) : KitoController
{
    // 1. CREATE (parent)
    /// <summary>Create a pickup code (parent)</summary>
    /// <remarks>
    /// Makes a code for one child, on one day, between two South African times.
    /// The answer holds the QR text and a backup code the teacher can type in.
    ///
    /// Each call makes a new code, so don't retry blindly.
    /// </remarks>
    /// <param name="req">Which child, who collects, and when.</param>
    /// <response code="200">The new code.</response>
    /// <response code="400">The window ends before it starts, or the date is in the past.</response>
    /// <response code="401">No token, or the token is invalid or expired.</response>
    /// <response code="404">You are not this child's parent, or the collector is not yours.</response>
    /// <response code="409">The collector has not accepted your request yet.</response>
    [HttpPost("api/v1/pickup-codes")]
    [ProducesResponseType<PickupCodeResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ValidationProblemDetails>(StatusCodes.Status400BadRequest)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict)]
    public async Task<IActionResult> Create(CreatePickupCodeRequest req, CancellationToken ct) =>
        Respond(await pickupCodes.CreateAsync(FirebaseUid, req, ct));

    // 2. CANCEL (parent)
    /// <summary>Cancel a pickup code (parent)</summary>
    /// <remarks>
    /// Cancelling twice is fine: the answer is the same.
    ///
    /// A teacher's phone only learns about this at its next sync (see docs/decisions/0004).
    /// </remarks>
    /// <param name="id">The code's id, from when it was created.</param>
    /// <response code="204">Cancelled.</response>
    /// <response code="401">No token, or the token is invalid or expired.</response>
    /// <response code="404">No such code for a child of yours.</response>
    /// <response code="409">Too late: the child was already collected with this code.</response>
    [HttpPost("api/v1/pickup-codes/{id:guid}/cancel")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict)]
    public async Task<IActionResult> Cancel(Guid id, CancellationToken ct) =>
        Respond(await pickupCodes.CancelAsync(FirebaseUid, id, ct));

    // 3. MY CODES (parent or collector)
    /// <summary>List my pickup codes</summary>
    /// <remarks>
    /// Codes that can still be used: the ones you collect with, and the ones you made for your child.
    /// Cancelled, used and expired codes are left out.
    ///
    /// `youCollect` is true for the codes you should show at the crèche yourself.
    /// </remarks>
    /// <response code="200">Your codes, earliest first. Empty if there are none.</response>
    /// <response code="401">No token, or the token is invalid or expired.</response>
    /// <response code="404">You have no account.</response>
    [HttpGet("api/v1/pickup-codes/mine")]
    [ProducesResponseType<List<MyPickupCode>>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Mine(CancellationToken ct) =>
        Respond(await pickupCodes.ListMineAsync(FirebaseUid, ct));

    // 4. CANCELLED LIST (teacher's phone)
    /// <summary>List cancelled pickup codes (teacher)</summary>
    /// <remarks>
    /// Only codes that are cancelled and not yet expired. The teacher's phone must refuse these.
    ///
    /// The full sync download includes this same list.
    /// </remarks>
    /// <param name="centreId">The centre you teach at.</param>
    /// <response code="200">The cancelled code ids, and the server time of this answer.</response>
    /// <response code="401">No token, or the token is invalid or expired.</response>
    /// <response code="404">You are not a teacher at this centre.</response>
    [HttpGet("api/v1/centres/{centreId:guid}/cancelled-pickup-codes")]
    [ProducesResponseType<CancelledCodesResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Cancelled(Guid centreId, CancellationToken ct) =>
        Respond(await pickupCodes.ListCancelledAsync(FirebaseUid, centreId, ct));
}
