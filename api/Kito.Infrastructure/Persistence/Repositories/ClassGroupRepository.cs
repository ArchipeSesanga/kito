using Kito.Application.Abstractions;
using Kito.Application.Contracts;
using Microsoft.EntityFrameworkCore;

namespace Kito.Infrastructure.Persistence.Repositories;

public class ClassGroupRepository(KitoDbContext db) : IClassGroupRepository
{
    public Task<List<CentreClass>> ListByCentreAsync(Guid centreId, CancellationToken ct) =>
        db.ClassGroups
            .Where(c => c.CentreId == centreId)
            .OrderBy(c => c.Name)
            .Select(c => new CentreClass(c.Id, c.Name))
            .ToListAsync(ct);

    public Task<bool> IsAtCentreAsync(Guid classGroupId, Guid centreId, CancellationToken ct) =>
        db.ClassGroups.AnyAsync(c => c.Id == classGroupId && c.CentreId == centreId, ct);
}
