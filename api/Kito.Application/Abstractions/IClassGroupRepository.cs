using Kito.Application.Contracts;

namespace Kito.Application.Abstractions;

public interface IClassGroupRepository
{
    /// <summary>Sorted by name.</summary>
    Task<List<CentreClass>> ListByCentreAsync(Guid centreId, CancellationToken ct);

    Task<bool> IsAtCentreAsync(Guid classGroupId, Guid centreId, CancellationToken ct);
}
