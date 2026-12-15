namespace Kito.Application.Abstractions;

public interface IUnitOfWork
{
    /// <summary>Saves all changes made to loaded objects in one transaction.</summary>
    Task SaveChangesAsync(CancellationToken ct);

    /// <summary>Runs the steps in one database transaction: all of them are saved, or none.</summary>
    Task InTransactionAsync(Func<Task> steps, CancellationToken ct);
}
