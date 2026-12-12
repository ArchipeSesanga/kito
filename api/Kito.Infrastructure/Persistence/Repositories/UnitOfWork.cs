using Kito.Application.Abstractions;

namespace Kito.Infrastructure.Persistence.Repositories;

public class UnitOfWork(KitoDbContext db) : IUnitOfWork
{
    public Task SaveChangesAsync(CancellationToken ct) => db.SaveChangesAsync(ct);
}
