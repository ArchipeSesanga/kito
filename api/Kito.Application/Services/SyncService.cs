using Kito.Application.Abstractions;
using Kito.Application.Common;
using Kito.Application.Contracts;
using Kito.Domain;

namespace Kito.Application.Services;

public class SyncService(
    IUserRepository users, IMembershipRepository memberships, IChildRepository children,
    IAttendanceRepository attendance, IReleaseRepository releaseStore,
    IPickupCodeRepository codes, TimeProvider clock)
{
    public async Task<Result<CentreSyncResponse>> GetAsync(string? uid, Guid centreId, CancellationToken ct)
    {
        var user = await users.FindByFirebaseUidAsync(uid, ct);
        if (user is null) return Error.NotFound;

        // Only a teacher at THIS centre
        if (!await memberships.IsPractitionerAsync(user.Id, centreId, ct)) return Error.NotFound;

        var now = clock.GetUtcNow();

        // "Today" means the South African day, from midnight to midnight
        var today = SaTime.Today(clock);
        var dayStart = SaTime.ToUtc(today, TimeOnly.MinValue);
        var dayEnd = SaTime.ToUtc(today.AddDays(1), TimeOnly.MinValue);

        var roster = await children.ListByCentreAsync(centreId, ct);
        var events = await attendance.ListForCentreAsync(centreId, dayStart, dayEnd, ct);
        // A release also means the child went home, even if no check-out arrived
        var releases = await releaseStore.ListForCentreAsync(centreId, dayStart, dayEnd, ct);

        var movements = events
            .Select(e => (e.ChildId, Movement: new Movement(e.OccurredAt, e.Type == AttendanceType.CheckIn)))
            .Concat(releases.Select(r => (r.ChildId, Movement: new Movement(r.ReleasedAt, Arrived: false))))
            .ToLookup(m => m.ChildId, m => m.Movement);

        var result = roster.Select(c =>
        {
            var (status, lastEventAt) = ChildDay.Summarise(movements[c.Id]);
            return new SyncChild(c.Id, c.FirstName, c.LastName, c.ClassGroupId, c.ClassName, status, lastEventAt);
        }).ToList();

        var cancelled = await codes.ListCancelledIdsAsync(centreId, now, ct);

        return new CentreSyncResponse(now, result, cancelled);
    }
}
