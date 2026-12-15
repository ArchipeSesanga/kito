using Kito.Application.Abstractions;
using Kito.Domain;
using Microsoft.EntityFrameworkCore;

namespace Kito.Infrastructure.Persistence.Repositories;

public class PickupCodeRepository(KitoDbContext db) : IPickupCodeRepository
{
    public void Add(PickupCode code) => db.PickupCodes.Add(code);

    public Task<PickupCode?> FindForGuardianAsync(Guid id, Guid userId, CancellationToken ct) =>
        db.PickupCodes.SingleOrDefaultAsync(p =>
            p.Id == id && db.Guardians.Any(g => g.ChildId == p.ChildId && g.UserId == userId), ct);

    public Task<PickupCode?> FindForPractitionerAsync(Guid id, Guid userId, CancellationToken ct) =>
        db.PickupCodes.SingleOrDefaultAsync(p =>
            p.Id == id &&
            db.Memberships.Any(m => m.UserId == userId && m.CentreId == p.CentreId
                                    && m.Role == Role.Practitioner), ct);

    public Task<List<PickupCode>> ListUsableByCollectorAsync(Guid collectorId, DateTimeOffset now, CancellationToken ct) =>
        db.PickupCodes
            .Where(p => p.CollectorId == collectorId && p.CancelledAt == null && p.ValidUntil > now
                        && !db.Releases.Any(r => r.PickupCodeId == p.Id))
            .ToListAsync(ct);

    public Task<List<PickupCode>> ListUsableForUserAsync(Guid userId, DateTimeOffset now, CancellationToken ct) =>
        db.PickupCodes
            .Include(p => p.Child).Include(p => p.Centre).Include(p => p.Collector)
            .Where(p => p.CancelledAt == null && p.ValidUntil > now
                        && !db.Releases.Any(r => r.PickupCodeId == p.Id)
                        && (
                            // I am the collector, and the parent still trusts me
                            (p.Collector!.CollectorUserId == userId
                             && p.Collector.Status == CollectorStatus.Accepted
                             && p.Collector.RemovedAt == null)
                            // or I made it, and I am still this child's parent
                            || (p.CreatedByUserId == userId
                                && db.Guardians.Any(g => g.ChildId == p.ChildId && g.UserId == userId))))
            .OrderBy(p => p.ValidFrom)
            .ToListAsync(ct);

    public Task<int> CancelUsableMadeByAsync(Guid userId, Guid centreId, DateTimeOffset now, CancellationToken ct) =>
        db.PickupCodes
            .Where(p => p.CreatedByUserId == userId && p.CentreId == centreId
                        && p.CancelledAt == null && p.ValidUntil > now
                        && !db.Releases.Any(r => r.PickupCodeId == p.Id))
            .ExecuteUpdateAsync(set => set.SetProperty(p => p.CancelledAt, now), ct);

    public Task<List<Guid>> ListCancelledIdsAsync(Guid centreId, DateTimeOffset now, CancellationToken ct) =>
        db.PickupCodes
            .Where(p => p.CentreId == centreId && p.CancelledAt != null && p.ValidUntil > now)
            .Select(p => p.Id)
            .ToListAsync(ct);
}
