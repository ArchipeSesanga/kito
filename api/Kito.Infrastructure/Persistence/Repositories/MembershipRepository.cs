using Kito.Application.Abstractions;
using Kito.Application.Contracts;
using Kito.Domain;
using Microsoft.EntityFrameworkCore;

namespace Kito.Infrastructure.Persistence.Repositories;

public class MembershipRepository(KitoDbContext db) : IMembershipRepository
{
    public Task<List<Role>> ListRolesAsync(Guid userId, Guid centreId, CancellationToken ct) =>
        db.Memberships
            .Where(m => m.CentreId == centreId && m.UserId == userId)
            .Select(m => m.Role)
            .ToListAsync(ct);

    public Task<List<MyMembership>> ListForUserAsync(Guid userId, CancellationToken ct) =>
        db.Memberships.Where(m => m.UserId == userId)
            .Select(m => new MyMembership(m.CentreId, m.Centre.Name, m.Role.ToString()))
            .ToListAsync(ct);

    public Task<bool> IsPractitionerAsync(Guid userId, Guid centreId, CancellationToken ct) =>
        db.Memberships.AnyAsync(m =>
            m.UserId == userId && m.CentreId == centreId && m.Role == Role.Practitioner, ct);

    public Task AddIfNewAsync(Guid userId, Guid centreId, Role role, CancellationToken ct) =>
        db.Database.ExecuteSqlInterpolatedAsync($"""
            INSERT INTO "Memberships" ("Id", "UserId", "CentreId", "Role")
            VALUES ({Guid.NewGuid()}, {userId}, {centreId}, {role.ToString()})
            ON CONFLICT DO NOTHING
            """, ct);

    public Task RemoveAsync(Guid userId, Guid centreId, Role role, CancellationToken ct) =>
        db.Memberships
            .Where(m => m.UserId == userId && m.CentreId == centreId && m.Role == role)
            .ExecuteDeleteAsync(ct);

    public async Task<bool> TeachesAllAsync(Guid userId, IReadOnlyCollection<Guid> childIds, CancellationToken ct)
    {
        var allowed = await db.Children
            .Where(c => childIds.Contains(c.Id))
            .CountAsync(c => db.Memberships.Any(m =>
                m.UserId == userId && m.CentreId == c.CentreId && m.Role == Role.Practitioner), ct);
        return allowed == childIds.Count;
    }
}
