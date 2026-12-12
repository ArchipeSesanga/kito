namespace Kito.Application.Abstractions;

public interface IUnitOfWork
{
    /// <summary>Saves all changes made to loaded objects in one transaction.</summary>
    Task SaveChangesAsync(CancellationToken ct);
}
