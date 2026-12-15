using Kito.Application.Abstractions;
using Kito.Application.Common;
using Kito.Application.Contracts;
using Kito.Domain;
using Microsoft.Extensions.Logging;

namespace Kito.Application.Services;

/// <summary>
/// The "Manage" area: staff (practitioners and admins) add children and link parents.
/// Making someone staff, or removing staff, is for admins only. Everyone else gets 404.
/// </summary>
public class ManageService(
    IUserRepository users, IMembershipRepository memberships, IChildRepository children,
    IClassGroupRepository classes, IPickupCodeRepository codes, IUnitOfWork unitOfWork,
    TimeProvider clock, ILogger<ManageService> log)
{
    public const int PageSize = 50;

    public async Task<Result<CentreUserPage>> ListUsersAsync(
        string? uid, Guid centreId, string? search, UserFilter filter, int page, CancellationToken ct)
    {
        if (await FindStaffAsync(uid, centreId, ct) is null) return Error.NotFound;
        if (page < 1) return Error.Invalid("The page starts at 1.");

        // "@thandi1" and "Thandi1" both find the App ID "thandi1"
        var text = search?.Trim().TrimStart('@').ToLowerInvariant();
        if (text?.Length > 100) return Error.Invalid("The search can be at most 100 characters.");

        // Ask for one extra, to know if there is another page
        var found = await users.ListForCentreAsync(
            centreId, string.IsNullOrEmpty(text) ? null : text, filter, (page - 1) * PageSize, PageSize + 1, ct);

        return new CentreUserPage(found.Take(PageSize).ToList(), page, found.Count > PageSize);
    }

    public async Task<Result<FamilyChild>> AddChildAsync(
        string? uid, Guid centreId, AddChildRequest req, CancellationToken ct)
    {
        var staff = await FindStaffAsync(uid, centreId, ct);
        if (staff is null) return Error.NotFound;

        // Sent before? Then give back the same child, without changing anything
        var existingCentre = await children.FindCentreIdAsync(req.Id, ct);
        if (existingCentre is not null)
            return existingCentre == centreId
                ? (await children.FindAtCentreAsync(req.Id, centreId, ct))!
                : Error.NotFound;   // that id is a child somewhere else

        var firstName = req.FirstName.Trim();
        var lastName = req.LastName.Trim();
        if (req.Id == Guid.Empty) return Error.Invalid("Send a new id for the child.");
        if (firstName.Length is 0 or > 100 || lastName.Length is 0 or > 100)
            return Error.Invalid("First and last name must be 1 to 100 characters.");
        if (!await classes.IsAtCentreAsync(req.ClassGroupId, centreId, ct)) return Error.NotFound;
        if (!await users.ExistsAsync(req.ParentUserId, ct)) return Error.NotFound;

        // All three, or none of them
        await unitOfWork.InTransactionAsync(async () =>
        {
            await memberships.AddIfNewAsync(req.ParentUserId, centreId, Role.Parent, ct);
            await children.AddIfNewAsync(new Child
            {
                Id = req.Id,
                CentreId = centreId,
                ClassGroupId = req.ClassGroupId,
                FirstName = firstName,
                LastName = lastName,
            }, ct);
            await children.AddGuardianIfNewAsync(req.Id, req.ParentUserId, ct);
        }, ct);

        // ids only in logs, never names (POPIA)
        log.LogInformation("Staff {StaffId} added child {ChildId} for parent {ParentId} at centre {CentreId}",
                           staff.Id, req.Id, req.ParentUserId, centreId);
        return (await children.FindAtCentreAsync(req.Id, centreId, ct))!;
    }

    public async Task<Result> LinkParentAsync(
        string? uid, Guid centreId, Guid childId, LinkParentRequest req, CancellationToken ct)
    {
        var staff = await FindStaffAsync(uid, centreId, ct);
        if (staff is null) return Error.NotFound;

        if (await children.FindAtCentreAsync(childId, centreId, ct) is null) return Error.NotFound;
        if (!await users.ExistsAsync(req.ParentUserId, ct)) return Error.NotFound;

        await unitOfWork.InTransactionAsync(async () =>
        {
            await memberships.AddIfNewAsync(req.ParentUserId, centreId, Role.Parent, ct);
            await children.AddGuardianIfNewAsync(childId, req.ParentUserId, ct);
        }, ct);

        log.LogInformation("Staff {StaffId} linked parent {ParentId} to child {ChildId}",
                           staff.Id, req.ParentUserId, childId);
        return Result.Success;
    }

    public async Task<Result> RemoveParentAsync(string? uid, Guid centreId, Guid userId, CancellationToken ct)
    {
        var staff = await FindStaffAsync(uid, centreId, ct);
        if (staff is null) return Error.NotFound;

        // The children stay. The parent loses the role, the links, and their codes that could still be used.
        var cancelled = 0;
        await unitOfWork.InTransactionAsync(async () =>
        {
            await memberships.RemoveAsync(userId, centreId, Role.Parent, ct);
            await children.RemoveGuardianLinksAsync(userId, centreId, ct);
            cancelled = await codes.CancelUsableMadeByAsync(userId, centreId, clock.GetUtcNow(), ct);
        }, ct);

        log.LogInformation(
            "Staff {StaffId} removed parent {ParentId} from centre {CentreId}; {Cancelled} pickup codes cancelled",
            staff.Id, userId, centreId, cancelled);
        return Result.Success;
    }

    public async Task<Result> AddStaffAsync(string? uid, Guid centreId, AddStaffRequest req, CancellationToken ct)
    {
        var admin = await FindAdminAsync(uid, centreId, ct);
        if (admin is null) return Error.NotFound;
        if (!await users.ExistsAsync(req.UserId, ct)) return Error.NotFound;

        await memberships.AddIfNewAsync(req.UserId, centreId, Role.Practitioner, ct);
        log.LogInformation("Admin {AdminId} made user {UserId} staff at centre {CentreId}",
                           admin.Id, req.UserId, centreId);
        return Result.Success;
    }

    public async Task<Result> RemoveStaffAsync(string? uid, Guid centreId, Guid userId, CancellationToken ct)
    {
        var admin = await FindAdminAsync(uid, centreId, ct);
        if (admin is null) return Error.NotFound;

        // Otherwise an admin could lock themselves out
        if (userId == admin.Id)
            return Error.Conflict("You can't remove your own roles", "Another admin has to do that.");

        await memberships.RemoveAsync(userId, centreId, Role.Practitioner, ct);
        log.LogInformation("Admin {AdminId} removed staff {UserId} from centre {CentreId}",
                           admin.Id, userId, centreId);
        return Result.Success;
    }

    public async Task<Result<List<Family>>> ListFamiliesAsync(string? uid, Guid centreId, CancellationToken ct)
    {
        if (await FindStaffAsync(uid, centreId, ct) is null) return Error.NotFound;

        return await children.ListFamiliesAsync(centreId, ct);
    }

    public async Task<Result<List<CentreClass>>> ListClassesAsync(string? uid, Guid centreId, CancellationToken ct)
    {
        if (await FindStaffAsync(uid, centreId, ct) is null) return Error.NotFound;

        return await classes.ListByCentreAsync(centreId, ct);
    }

    // A practitioner or an admin at THIS centre. Null becomes 404.
    private async Task<User?> FindStaffAsync(string? uid, Guid centreId, CancellationToken ct)
    {
        var user = await users.FindByFirebaseUidAsync(uid, ct);
        if (user is null) return null;
        var roles = await memberships.ListRolesAsync(user.Id, centreId, ct);
        return roles.Contains(Role.Practitioner) || roles.Contains(Role.Admin) ? user : null;
    }

    private async Task<User?> FindAdminAsync(string? uid, Guid centreId, CancellationToken ct)
    {
        var user = await users.FindByFirebaseUidAsync(uid, ct);
        if (user is null) return null;
        return (await memberships.ListRolesAsync(user.Id, centreId, ct)).Contains(Role.Admin) ? user : null;
    }
}
