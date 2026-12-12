using Kito.Domain;

namespace Kito.Application.Abstractions;

public interface IPickupCodeRepository
{
    void Add(PickupCode code);
    Task<PickupCode?> FindForGuardianAsync(Guid id, Guid userId, CancellationToken ct);
    Task<PickupCode?> FindForPractitionerAsync(Guid id, Guid userId, CancellationToken ct);

    /// <summary>A collector's codes that could still be used: not cancelled, expired or used.</summary>
    Task<List<PickupCode>> ListUsableByCollectorAsync(Guid collectorId, DateTimeOffset now, CancellationToken ct);

    /// <summary>Cancelled codes somebody could still try to use: the teacher's phone must refuse these.</summary>
    Task<List<Guid>> ListCancelledIdsAsync(Guid centreId, DateTimeOffset now, CancellationToken ct);
}
