using System.ComponentModel;
using Kito.Application.Contracts;
using Kito.Application.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Kito.Api.Controllers;

/// <summary>Children arriving and leaving.</summary>
[ApiController]
[Description("Teachers upload check-ins and check-outs, including ones recorded while offline.")]
[Route("api/v1/attendance-events")]
[Authorize]
public class AttendanceEventsController(AttendanceService attendance) : KitoController
{
    /// <summary>Upload check-ins and check-outs (teacher)</summary>
    /// <remarks>
    /// The phone sends the events waiting in its outbox. Sending the same one again is safe:
    /// the event id is made on the phone, and copies are ignored.
    ///
    /// All children are checked first. If any child is not at a centre where you teach,
    /// nothing is saved and you get 404.
    /// </remarks>
    /// <param name="events">The events waiting on the phone.</param>
    /// <response code="200">The ids the server now has. The phone can remove them from its outbox.</response>
    /// <response code="400">The body is not in the expected shape.</response>
    /// <response code="401">No token, or the token is invalid or expired.</response>
    /// <response code="404">You have no account, or one of the children is not yours to record.</response>
    [HttpPost]
    [ProducesResponseType<AttendanceUploadResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ValidationProblemDetails>(StatusCodes.Status400BadRequest)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Post(List<AttendanceEventDto> events, CancellationToken ct) =>
        Respond(await attendance.UploadAsync(FirebaseUid, events, ct));
}