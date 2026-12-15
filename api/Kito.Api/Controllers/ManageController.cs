using System.ComponentModel;
using Kito.Application.Contracts;
using Kito.Application.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Kito.Api.Controllers;

/// <summary>Staff manage who belongs to the centre.</summary>
[ApiController]
[Description("Practitioners and admins add children and link or remove parents. Only admins make or remove staff. Anyone else gets 404.")]
[Authorize]
[Route("api/v1/centres/{centreId:guid}")]
public class ManageController(ManageService manage) : KitoController
{
    /// <summary>List users (staff)</summary>
    /// <remarks>
    /// Everyone with a Kito account, sorted by name, 50 per page. No emails: only names and App IDs.
    ///
    /// `search` matches part of a name or App ID, ignoring capitals and a leading @.
    /// </remarks>
    /// <param name="centreId">The centre you work at.</param>
    /// <param name="search">Part of a name or App ID. Leave out to list everyone.</param>
    /// <param name="filter">All, Parents, Staff (practitioners and admins) or NotLinked (no role here).</param>
    /// <param name="page">Which page, starting at 1.</param>
    /// <response code="200">One page of users.</response>
    /// <response code="400">The page is below 1, or the search is too long.</response>
    /// <response code="401">No token, or the token is invalid or expired.</response>
    /// <response code="404">You are not a practitioner or admin at this centre.</response>
    [HttpGet("users")]
    [ProducesResponseType<CentreUserPage>(StatusCodes.Status200OK)]
    [ProducesResponseType<ValidationProblemDetails>(StatusCodes.Status400BadRequest)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Users(Guid centreId, string? search, CancellationToken ct,
                                           UserFilter filter = UserFilter.All, int page = 1) =>
        Respond(await manage.ListUsersAsync(FirebaseUid, centreId, search, filter, page, ct));

    /// <summary>Add a child and their parent (staff)</summary>
    /// <remarks>
    /// In one step: the user becomes a Parent here (if they weren't), the child is created,
    /// and the two are linked.
    ///
    /// Safe to repeat: sending the same `id` again returns the child you already added.
    /// </remarks>
    /// <param name="centreId">The centre you work at.</param>
    /// <param name="req">The child, their class and their parent.</param>
    /// <response code="200">The child.</response>
    /// <response code="400">A name is missing or too long, or the id is empty.</response>
    /// <response code="401">No token, or the token is invalid or expired.</response>
    /// <response code="404">You are not staff here, or there is no such class here or no such user.</response>
    [HttpPost("children")]
    [ProducesResponseType<FamilyChild>(StatusCodes.Status200OK)]
    [ProducesResponseType<ValidationProblemDetails>(StatusCodes.Status400BadRequest)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> AddChild(Guid centreId, AddChildRequest req, CancellationToken ct) =>
        Respond(await manage.AddChildAsync(FirebaseUid, centreId, req, ct));

    /// <summary>Link another parent to a child (staff)</summary>
    /// <remarks>The user becomes a Parent here if they weren't. Linking twice is fine.</remarks>
    /// <param name="centreId">The centre you work at.</param>
    /// <param name="childId">A child at this centre.</param>
    /// <param name="req">The parent.</param>
    /// <response code="204">Linked.</response>
    /// <response code="401">No token, or the token is invalid or expired.</response>
    /// <response code="404">You are not staff here, or there is no such child here or no such user.</response>
    [HttpPost("children/{childId:guid}/parents")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> LinkParent(
        Guid centreId, Guid childId, LinkParentRequest req, CancellationToken ct) =>
        Respond(await manage.LinkParentAsync(FirebaseUid, centreId, childId, req, ct));

    /// <summary>Remove a parent from the centre (staff)</summary>
    /// <remarks>
    /// Takes away their Parent role here and unlinks them from their children here.
    /// The children and the account stay. Their pickup codes that could still be used are cancelled.
    /// Removing twice is fine.
    ///
    /// A teacher's phone only learns about the cancelled codes at its next sync (see docs/decisions/0004).
    /// </remarks>
    /// <param name="centreId">The centre you work at.</param>
    /// <param name="userId">The parent.</param>
    /// <response code="204">Removed.</response>
    /// <response code="401">No token, or the token is invalid or expired.</response>
    /// <response code="404">You are not a practitioner or admin at this centre.</response>
    [HttpDelete("parents/{userId:guid}")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> RemoveParent(Guid centreId, Guid userId, CancellationToken ct) =>
        Respond(await manage.RemoveParentAsync(FirebaseUid, centreId, userId, ct));

    /// <summary>Make someone staff (admin)</summary>
    /// <remarks>They become a Practitioner (teacher) here. Doing it twice is fine.</remarks>
    /// <param name="centreId">The centre you are an admin of.</param>
    /// <param name="req">Who.</param>
    /// <response code="204">They are staff.</response>
    /// <response code="401">No token, or the token is invalid or expired.</response>
    /// <response code="404">You are not an admin at this centre, or there is no such user.</response>
    [HttpPost("staff")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> AddStaff(Guid centreId, AddStaffRequest req, CancellationToken ct) =>
        Respond(await manage.AddStaffAsync(FirebaseUid, centreId, req, ct));

    /// <summary>Remove staff (admin)</summary>
    /// <remarks>Takes away their Practitioner role here. The account stays. Removing twice is fine.</remarks>
    /// <param name="centreId">The centre you are an admin of.</param>
    /// <param name="userId">Who.</param>
    /// <response code="204">They are no longer staff.</response>
    /// <response code="401">No token, or the token is invalid or expired.</response>
    /// <response code="404">You are not an admin at this centre.</response>
    /// <response code="409">You tried to remove yourself.</response>
    [HttpDelete("staff/{userId:guid}")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict)]
    public async Task<IActionResult> RemoveStaff(Guid centreId, Guid userId, CancellationToken ct) =>
        Respond(await manage.RemoveStaffAsync(FirebaseUid, centreId, userId, ct));

    /// <summary>List families (staff)</summary>
    /// <param name="centreId">The centre you work at.</param>
    /// <response code="200">Parents here, sorted by name, each with their children here.</response>
    /// <response code="401">No token, or the token is invalid or expired.</response>
    /// <response code="404">You are not a practitioner or admin at this centre.</response>
    [HttpGet("families")]
    [ProducesResponseType<List<Family>>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Families(Guid centreId, CancellationToken ct) =>
        Respond(await manage.ListFamiliesAsync(FirebaseUid, centreId, ct));

    /// <summary>List classes (staff)</summary>
    /// <param name="centreId">The centre you work at.</param>
    /// <response code="200">Classes, sorted by name.</response>
    /// <response code="401">No token, or the token is invalid or expired.</response>
    /// <response code="404">You are not a practitioner or admin at this centre.</response>
    [HttpGet("classes")]
    [ProducesResponseType<List<CentreClass>>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Classes(Guid centreId, CancellationToken ct) =>
        Respond(await manage.ListClassesAsync(FirebaseUid, centreId, ct));
}
