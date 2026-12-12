using Kito.Application.Abstractions;
using Kito.Application.Contracts;
using Kito.Domain;
using Microsoft.EntityFrameworkCore;

namespace Kito.Infrastructure.Persistence.Repositories;

public class CollectorRepository(KitoDbContext db) : ICollectorRepository
{
    public Task<List<Collector>> ListForParentAsync(Guid parentId, CancellationToken ct) =>
        Active(parentId).OrderBy(c => c.FirstName).ThenBy(c => c.LastName).ToListAsync(ct);

    // The unique indexes stop duplicates, even if the phone sends this twice at once
    public Task AddIfNewAsync(Collector c, CancellationToken ct) =>
        c.CollectorUserId is not null
            ? db.Database.ExecuteSqlInterpolatedAsync($"""
                INSERT INTO "Collectors"
                    ("Id", "ParentUserId", "CollectorUserId", "FirstName", "LastName", "Status", "CreatedAt")
                VALUES ({c.Id}, {c.ParentUserId}, {c.CollectorUserId}, {c.FirstName}, {c.LastName},
                        {c.Status.ToString()}, {c.CreatedAt})
                ON CONFLICT DO NOTHING
                """, ct)
            : db.Database.ExecuteSqlInterpolatedAsync($"""
                INSERT INTO "Collectors"
                    ("Id", "ParentUserId", "FirstName", "LastName", "Email", "Status", "CreatedAt")
                VALUES ({c.Id}, {c.ParentUserId}, {c.FirstName}, {c.LastName}, {c.Email},
                        {c.Status.ToString()}, {c.CreatedAt})
                ON CONFLICT DO NOTHING
                """, ct);

    public Task<Collector> GetActiveByUserAsync(Guid parentId, Guid collectorUserId, CancellationToken ct) =>
        Active(parentId).SingleAsync(c => c.CollectorUserId == collectorUserId, ct);

    public Task<Collector> GetActiveByEmailAsync(Guid parentId, string email, CancellationToken ct) =>
        Active(parentId).SingleAsync(c => c.Email == email, ct);

    public Task<Collector?> FindActiveForParentAsync(Guid id, Guid parentId, CancellationToken ct) =>
        Active(parentId).SingleOrDefaultAsync(c => c.Id == id, ct);

    public Task<Collector?> FindForParentAsync(Guid id, Guid parentId, CancellationToken ct) =>
        db.Collectors.SingleOrDefaultAsync(c => c.Id == id && c.ParentUserId == parentId, ct);

    public Task<Collector?> FindRequestAsync(Guid id, Guid invitedUserId, CancellationToken ct) =>
        db.Collectors.SingleOrDefaultAsync(c =>
            c.Id == id && c.CollectorUserId == invitedUserId && c.RemovedAt == null, ct);

    public Task<List<CollectorRequestResponse>> ListPendingRequestsAsync(Guid invitedUserId, CancellationToken ct) =>
        db.Collectors
            .Where(c => c.CollectorUserId == invitedUserId && c.Status == CollectorStatus.Pending && c.RemovedAt == null)
            .OrderBy(c => c.CreatedAt)
            .Select(c => new CollectorRequestResponse(c.Id, c.ParentUser.DisplayName, c.CreatedAt))
            .ToListAsync(ct);

    private IQueryable<Collector> Active(Guid parentId) =>
        db.Collectors.Where(c => c.ParentUserId == parentId && c.RemovedAt == null);
}
