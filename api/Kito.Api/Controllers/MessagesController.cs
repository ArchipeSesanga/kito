using System.ComponentModel;
using Kito.Application.Contracts;
using Kito.Application.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Kito.Api.Controllers;

/// <summary>Messages from Kito to its users.</summary>
[ApiController]
[Description("Staff send a message to one person, who reads it in the app. Nobody can answer yet.")]
[Authorize]
public class MessagesController(MessageService messages) : KitoController
{
    /// <summary>Send a message (staff)</summary>
    /// <remarks>
    /// The person sees it as a message from Kito, without the sender's name.
    ///
    /// Safe to repeat: sending the same `id` again doesn't send a second message.
    /// </remarks>
    /// <param name="centreId">The centre you work at.</param>
    /// <param name="req">Who it is for, and the text.</param>
    /// <response code="204">Sent.</response>
    /// <response code="400">The text is empty or too long, or the id is empty.</response>
    /// <response code="401">No token, or the token is invalid or expired.</response>
    /// <response code="404">You are not a practitioner or admin at this centre, or there is no such user.</response>
    [HttpPost("api/v1/centres/{centreId:guid}/messages")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType<ValidationProblemDetails>(StatusCodes.Status400BadRequest)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Send(Guid centreId, SendMessageRequest req, CancellationToken ct) =>
        Respond(await messages.SendAsync(FirebaseUid, centreId, req, ct));

    /// <summary>List my messages</summary>
    /// <response code="200">Your 100 newest messages, newest first.</response>
    /// <response code="401">No token, or the token is invalid or expired.</response>
    /// <response code="404">You have no Kito account yet.</response>
    [HttpGet("api/v1/messages")]
    [ProducesResponseType<List<MyMessage>>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Mine(CancellationToken ct) =>
        Respond(await messages.ListMineAsync(FirebaseUid, ct));

    /// <summary>Mark my messages as read</summary>
    /// <remarks>Doing it twice is fine. Messages that aren't yours are ignored.</remarks>
    /// <param name="req">The messages that were shown.</param>
    /// <response code="204">Marked as read.</response>
    /// <response code="400">More than 100 ids.</response>
    /// <response code="401">No token, or the token is invalid or expired.</response>
    /// <response code="404">You have no Kito account yet.</response>
    [HttpPost("api/v1/messages/read")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType<ValidationProblemDetails>(StatusCodes.Status400BadRequest)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> MarkRead(ReadMessagesRequest req, CancellationToken ct) =>
        Respond(await messages.MarkReadAsync(FirebaseUid, req, ct));
}
