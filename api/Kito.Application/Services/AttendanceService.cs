using Kito.Application.Abstractions;
using Kito.Application.Common;
using Kito.Application.Contracts;
using Kito.Domain;

namespace Kito.Application.Services;

public class AttendanceService(
    IUserRepository users, IMembershipRepository memberships,
    IAttendanceRepository attendance, TimeProvider clock)
{
    public async Task<Result<AttendanceUploadResponse>> UploadAsync(
        string? uid, IReadOnlyList<AttendanceEventDto> events, CancellationToken ct)
    {
        var user = await users.FindByFirebaseUidAsync(uid, ct);
        if (user is null) return Error.NotFound;

        // 1. Check the teacher works at each child's centre, before saving anything
        var childIds = events.Select(e => e.ChildId).Distinct().ToList();
        if (!await memberships.TeachesAllAsync(user.Id, childIds, ct)) return Error.NotFound;

        // 2. Save each event. If the id already exists, it is skipped.
        var now = clock.GetUtcNow();
        foreach (var e in events)
        {
            await attendance.AddIfNewAsync(new AttendanceEvent
            {
                Id = e.Id,
                ChildId = e.ChildId,
                Type = e.Type,
                OccurredAt = e.OccurredAt,
                ReceivedAt = now,
                RecordedByUserId = user.Id,
                DeviceId = e.DeviceId,
            }, ct);
        }

        return new AttendanceUploadResponse(events.Select(e => e.Id).ToList());
    }
}
