using Kito.Application.Abstractions;
using Kito.Domain;
using Microsoft.EntityFrameworkCore;

namespace Kito.Infrastructure.Persistence.Repositories;

public class AttendanceRepository(KitoDbContext db) : IAttendanceRepository
{
    public Task AddIfNewAsync(AttendanceEvent e, CancellationToken ct) =>
        db.Database.ExecuteSqlInterpolatedAsync($"""
            INSERT INTO "AttendanceEvents"
                ("Id", "ChildId", "Type", "OccurredAt", "ReceivedAt", "RecordedByUserId", "DeviceId")
            VALUES ({e.Id}, {e.ChildId}, {e.Type.ToString()}, {e.OccurredAt.ToUniversalTime()},
                    {e.ReceivedAt}, {e.RecordedByUserId}, {e.DeviceId})
            ON CONFLICT ("Id") DO NOTHING
            """, ct);

    public Task<List<AttendanceRecord>> ListForChildAsync(Guid childId, DateTimeOffset from, CancellationToken ct) =>
        db.AttendanceEvents
            .Where(e => e.ChildId == childId && e.OccurredAt >= from)
            .OrderByDescending(e => e.OccurredAt)
            .Select(e => new AttendanceRecord(e.ChildId, e.Type, e.OccurredAt))
            .ToListAsync(ct);

    public Task<List<AttendanceRecord>> ListForCentreAsync(
        Guid centreId, DateTimeOffset from, DateTimeOffset until, CancellationToken ct) =>
        db.AttendanceEvents
            .Where(e => e.Child.CentreId == centreId && e.OccurredAt >= from && e.OccurredAt < until)
            .OrderBy(e => e.OccurredAt).ThenBy(e => e.ReceivedAt)
            .Select(e => new AttendanceRecord(e.ChildId, e.Type, e.OccurredAt))
            .ToListAsync(ct);
    public Task<List<AttendanceRecord>> ListForGuardianAsync(
    Guid userId, DateTimeOffset from, DateTimeOffset until, CancellationToken ct) =>
    db.AttendanceEvents
        .Where(e => db.Guardians.Any(g => g.ChildId == e.ChildId && g.UserId == userId)
                    && e.OccurredAt >= from && e.OccurredAt < until)
        .Select(e => new AttendanceRecord(e.ChildId, e.Type, e.OccurredAt))
        .ToListAsync(ct);
}
