using Kito.Application.Abstractions;

namespace Kito.Infrastructure.Persistence.Repositories;

public class UnitOfWork(KitoDbContext db) : IUnitOfWork
{
    public Task SaveChangesAsync(CancellationToken ct) => db.SaveChangesAsync(ct);

    public async Task InTransactionAsync(Func<Task> steps, CancellationToken ct)
    {
        await using var transaction = await db.Database.BeginTransactionAsync(ct);
        await steps();
        // Not reached if a step throws: the transaction is then rolled back
        await transaction.CommitAsync(ct);
    }
}
