using Kito.Application.Abstractions;
using Kito.Application.Common;
using Kito.Application.Contracts;
using Kito.Domain;

namespace Kito.Application.Services;

public class ChildService(
    IUserRepository users, IChildRepository children, IMembershipRepository memberships,
    IAttendanceRepository attendance, TimeProvider clock)
{
    public async Task<Result<ChildDetailResponse>> GetAsync(string? uid, Guid id, CancellationToken ct)
    {
        var user = await users.FindByFirebaseUidAsync(uid, ct);
        if (user is null) return Error.NotFound;

        var child = await children.FindOverviewAsync(id, ct);
        if (child is null) return Error.NotFound;

        // How is this user connected to the child?
        var isParent = await children.IsGuardianAsync(id, user.Id, ct);
        var roles = await memberships.ListRolesAsync(user.Id, child.CentreId, ct);

        // Not connected at all? Then act as if the child doesn't exist
        var isAdmin = roles.Contains(Role.Admin);
        if (!isParent && !isAdmin && !roles.Contains(Role.Practitioner)) return Error.NotFound;

        // Money is private to the family and the crèche's admins. Teachers get null.
        List<ChildFee>? fees = null;
        long? owed = null;
        if (isParent || isAdmin)
        {
            fees = await children.ListFeesAsync(id, ct);
            owed = fees.Where(f => f.PaidAt == null).Sum(f => f.AmountCents);
        }

        // From midnight (South African time) 29 days ago until now
        var from = SaTime.ToUtc(SaTime.Today(clock).AddDays(-29), TimeOnly.MinValue);
        var events = await attendance.ListForChildAsync(id, from, ct);

        // Only teachers can upload attendance (see AttendanceService), so that is the role
        var recent = events
            .Select(e => new ChildAttendance(e.Type.ToString(), e.OccurredAt, nameof(Role.Practitioner)))
            .ToList();

        return new ChildDetailResponse(id, child.FirstName, child.LastName, child.CentreName,
                                       child.ClassName, owed, fees, recent);
    }
}
