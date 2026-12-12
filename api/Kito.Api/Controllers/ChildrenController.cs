using System.ComponentModel;
using Kito.Application.Contracts;
using Kito.Application.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Kito.Api.Controllers;

/// <summary>One child's details.</summary>
[ApiController]
[Description("A child's class and recent attendance. Parents and crèche admins also see fees.")]
[Authorize]
[Route("api/v1/children")]
public class ChildrenController(ChildService children) : KitoController
{
    /// <summary>Get a child's details (parent, teacher or admin)</summary>
    /// <remarks>
    /// Attendance covers today and the 29 days before it, in South African days.
    ///
    /// Parents and admins also get the fees. For teachers, `fees` and `feesOwedCents` are null.
    /// </remarks>
    /// <param name="id">The child.</param>
    /// <response code="200">The child and their recent attendance, plus fees if you may see them.</response>
    /// <response code="401">No token, or the token is invalid or expired.</response>
    /// <response code="404">No such child, or you are not their parent, or a teacher or admin at their crèche.</response>
    [HttpGet("{id:guid}")]
    [ProducesResponseType<ChildDetailResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Get(Guid id, CancellationToken ct) =>
        Respond(await children.GetAsync(FirebaseUid, id, ct));
}
