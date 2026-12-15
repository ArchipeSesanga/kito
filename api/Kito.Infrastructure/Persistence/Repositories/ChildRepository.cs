using Kito.Application.Abstractions;
using Kito.Application.Contracts;
using Kito.Domain;
using Microsoft.EntityFrameworkCore;

namespace Kito.Infrastructure.Persistence.Repositories;

public class ChildRepository(KitoDbContext db) : IChildRepository
{
    public Task<ChildOverview?> FindOverviewAsync(Guid childId, CancellationToken ct) =>
        db.Children
            .Where(c => c.Id == childId)
            .Select(c => new ChildOverview(c.CentreId, c.FirstName, c.LastName, c.Centre.Name, c.ClassGroup.Name))
            .SingleOrDefaultAsync(ct);

    public Task<Child?> FindForGuardianAsync(Guid childId, Guid userId, CancellationToken ct) =>
        db.Children.SingleOrDefaultAsync(c =>
            c.Id == childId && db.Guardians.Any(g => g.ChildId == c.Id && g.UserId == userId), ct);

    public Task<bool> IsGuardianAsync(Guid childId, Guid userId, CancellationToken ct) =>
        db.Guardians.AnyAsync(g => g.ChildId == childId && g.UserId == userId, ct);

    public Task<bool> HasChildrenAsync(Guid userId, CancellationToken ct) =>
        db.Guardians.AnyAsync(g => g.UserId == userId, ct);

    public Task<List<MyChild>> ListForGuardianAsync(Guid userId, CancellationToken ct) =>
        db.Guardians.Where(g => g.UserId == userId)
            .Select(g => new MyChild(g.Child.Id, g.Child.FirstName, g.Child.CentreId, null, null))
            .ToListAsync(ct);

    public Task<List<RosterChild>> ListByCentreAsync(Guid centreId, CancellationToken ct) =>
        db.Children
            .Where(c => c.CentreId == centreId)
            .OrderBy(c => c.FirstName).ThenBy(c => c.LastName)
            .Select(c => new RosterChild(c.Id, c.FirstName, c.LastName, c.ClassGroupId, c.ClassGroup.Name))
            .ToListAsync(ct);

    public Task<List<ChildFee>> ListFeesAsync(Guid childId, CancellationToken ct) =>
        db.FeeCharges
            .Where(f => f.ChildId == childId)
            .OrderBy(f => f.DueDate)
            .Select(f => new ChildFee(f.Id, f.AmountCents, f.Description, f.DueDate, f.PaidAt))
            .ToListAsync(ct);

    public Task<Guid?> FindCentreIdAsync(Guid childId, CancellationToken ct) =>
        db.Children.Where(c => c.Id == childId).Select(c => (Guid?)c.CentreId).SingleOrDefaultAsync(ct);

    public Task<FamilyChild?> FindAtCentreAsync(Guid childId, Guid centreId, CancellationToken ct) =>
        db.Children
            .Where(c => c.Id == childId && c.CentreId == centreId)
            .Select(c => new FamilyChild(c.Id, c.FirstName, c.LastName, c.ClassGroupId, c.ClassGroup.Name))
            .SingleOrDefaultAsync(ct);

    public Task AddIfNewAsync(Child child, CancellationToken ct) =>
        db.Database.ExecuteSqlInterpolatedAsync($"""
            INSERT INTO "Children" ("Id", "CentreId", "ClassGroupId", "FirstName", "LastName")
            VALUES ({child.Id}, {child.CentreId}, {child.ClassGroupId}, {child.FirstName}, {child.LastName})
            ON CONFLICT DO NOTHING
            """, ct);

    public Task AddGuardianIfNewAsync(Guid childId, Guid userId, CancellationToken ct) =>
        db.Database.ExecuteSqlInterpolatedAsync($"""
            INSERT INTO "Guardians" ("ChildId", "UserId")
            VALUES ({childId}, {userId})
            ON CONFLICT DO NOTHING
            """, ct);

    public Task RemoveGuardianLinksAsync(Guid userId, Guid centreId, CancellationToken ct) =>
        db.Guardians
            .Where(g => g.UserId == userId && g.Child.CentreId == centreId)
            .ExecuteDeleteAsync(ct);

    public Task<List<Family>> ListFamiliesAsync(Guid centreId, CancellationToken ct) =>
        db.Memberships
            .Where(m => m.CentreId == centreId && m.Role == Role.Parent)
            .OrderBy(m => m.User.DisplayName).ThenBy(m => m.User.AppId)
            .Select(m => new Family(m.UserId, m.User.DisplayName, m.User.AppId,
                db.Guardians
                    .Where(g => g.UserId == m.UserId && g.Child.CentreId == centreId)
                    .OrderBy(g => g.Child.FirstName).ThenBy(g => g.Child.LastName)
                    .Select(g => new FamilyChild(g.ChildId, g.Child.FirstName, g.Child.LastName,
                                                 g.Child.ClassGroupId, g.Child.ClassGroup.Name))
                    .ToList()))
            .ToListAsync(ct);
}
