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
            .Select(g => new MyChild(g.Child.Id, g.Child.FirstName, g.Child.CentreId))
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
}
