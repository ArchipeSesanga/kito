using Kito.Domain;

namespace Kito.Application.Abstractions;

public interface IPickupCodeRepository
{
    void Add(PickupCode code);
    Task<PickupCode?> FindForGuardianAsync(Guid id, Guid userId, CancellationToken ct);
    Task<PickupCode?> FindForPractitionerAsync(Guid id, Guid userId, CancellationToken ct);

    /// <summary>A collector's codes that could still be used: not cancelled, expired or used.</summary>
    Task<List<PickupCode>> ListUsableByCollectorAsync(Guid collectorId, DateTimeOffset now, CancellationToken ct);

    /// <summary>
    /// Usable codes this person may see: ones they collect with, and ones they made for their own child.
    /// Comes with the child, centre and collector.
    /// </summary>
    Task<List<PickupCode>> ListUsableForUserAsync(Guid userId, DateTimeOffset now, CancellationToken ct);

    /// <summary>Cancelled codes somebody could still try to use: the teacher's phone must refuse these.</summary>
    /// <summary>Cancels the codes this parent made at this centre that could still be used. Returns how many.</summary>
    Task<int> CancelUsableMadeByAsync(Guid userId, Guid centreId, DateTimeOffset now, CancellationToken ct);

    Task<List<Guid>> ListCancelledIdsAsync(Guid centreId, DateTimeOffset now, CancellationToken ct);
}
