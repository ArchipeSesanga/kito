using System.ComponentModel;
using Kito.Api.Common;
using Kito.Application.Contracts;
using Kito.Application.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.RateLimiting;

namespace Kito.Api.Controllers;

/// <summary>The people a parent trusts to collect their children.</summary>
[ApiController]
[Description("Parents add and remove collectors. Invited Kito users accept or decline.")]
[Authorize]
public class CollectorsController(CollectorService collectors) : KitoController
{
    /// <summary>List my collectors (parent)</summary>
    /// <response code="200">Your collectors. Removed ones are left out.</response>
    /// <response code="401">No token, or the token is invalid or expired.</response>
    /// <response code="404">You have no Kito account yet.</response>
    [HttpGet("api/v1/collectors")]
    [ProducesResponseType<List<MyCollector>>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Mine(CancellationToken ct) =>
        Respond(await collectors.ListMineAsync(FirebaseUid, ct));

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
    public async Task<IActionResult> Lookup(CollectorLookupRequest req, CancellationToken ct) =>
        Respond(await collectors.LookupAsync(FirebaseUid, req, ct));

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
    public async Task<IActionResult> Add(CreateCollectorRequest req, CancellationToken ct) =>
        Respond(await collectors.AddAsync(FirebaseUid, req, ct));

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
    public async Task<IActionResult> Remove(Guid id, CancellationToken ct) =>
        Respond(await collectors.RemoveAsync(FirebaseUid, id, ct));

    /// <summary>List requests sent to me</summary>
    /// <response code="200">Parents waiting for your answer.</response>
    /// <response code="401">No token, or the token is invalid or expired.</response>
    /// <response code="404">You have no Kito account yet.</response>
    [HttpGet("api/v1/collector-requests")]
    [ProducesResponseType<List<CollectorRequestResponse>>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Requests(CancellationToken ct) =>
        Respond(await collectors.ListRequestsAsync(FirebaseUid, ct));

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
    public async Task<IActionResult> Accept(Guid id, CancellationToken ct) =>
        Respond(await collectors.AcceptAsync(FirebaseUid, id, ct));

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
    public async Task<IActionResult> Decline(Guid id, CancellationToken ct) =>
        Respond(await collectors.DeclineAsync(FirebaseUid, id, ct));
}
