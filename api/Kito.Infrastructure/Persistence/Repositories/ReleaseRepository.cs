using Kito.Application.Abstractions;
using Kito.Domain;
using Microsoft.EntityFrameworkCore;

namespace Kito.Infrastructure.Persistence.Repositories;

public class ReleaseRepository(KitoDbContext db) : IReleaseRepository
{
    public async Task<bool> TryAddAsync(Release r, CancellationToken ct) =>
        await db.Database.ExecuteSqlInterpolatedAsync($"""
            INSERT INTO "Releases"
                ("Id", "PickupCodeId", "ChildId", "PractitionerUserId", "ReleasedAt", "ReceivedAt",
                 "VerifiedOffline", "IdChecked", "DeviceId", "CodeWasCancelled")
            VALUES ({r.Id}, {r.PickupCodeId}, {r.ChildId}, {r.PractitionerUserId}, {r.ReleasedAt.ToUniversalTime()},
                    {r.ReceivedAt}, {r.VerifiedOffline}, {r.IdChecked}, {r.DeviceId}, {r.CodeWasCancelled})
            ON CONFLICT DO NOTHING
            """, ct) == 1;

    public Task<bool> ExistsAsync(Guid releaseId, CancellationToken ct) =>
        db.Releases.AnyAsync(r => r.Id == releaseId, ct);

    public Task<bool> IsCodeUsedAsync(Guid pickupCodeId, CancellationToken ct) =>
        db.Releases.AnyAsync(r => r.PickupCodeId == pickupCodeId, ct);

    public Task<List<ChildReleased>> ListForCentreAsync(
        Guid centreId, DateTimeOffset from, DateTimeOffset until, CancellationToken ct) =>
        db.Releases
            .Where(r => r.PickupCode.CentreId == centreId && r.ReleasedAt >= from && r.ReleasedAt < until)
            .Select(r => new ChildReleased(r.ChildId, r.ReleasedAt))
            .ToListAsync(ct);
    public Task<List<ChildReleased>> ListForGuardianAsync(
    Guid userId, DateTimeOffset from, DateTimeOffset until, CancellationToken ct) =>
    db.Releases
        .Where(r => db.Guardians.Any(g => g.ChildId == r.ChildId && g.UserId == userId)
                    && r.ReleasedAt >= from && r.ReleasedAt < until)
        .Select(r => new ChildReleased(r.ChildId, r.ReleasedAt))
        .ToListAsync(ct);        
}
