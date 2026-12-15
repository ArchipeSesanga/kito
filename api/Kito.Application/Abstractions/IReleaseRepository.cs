using Kito.Domain;

namespace Kito.Application.Abstractions;

public record ChildReleased(Guid ChildId, DateTimeOffset ReleasedAt);

public interface IReleaseRepository
{
    /// <summary>False means nothing was saved: this release id or this pickup code is already there.</summary>
    Task<bool> TryAddAsync(Release release, CancellationToken ct);

    Task<bool> ExistsAsync(Guid releaseId, CancellationToken ct);
    Task<bool> IsCodeUsedAsync(Guid pickupCodeId, CancellationToken ct);
    Task<List<ChildReleased>> ListForCentreAsync(Guid centreId, DateTimeOffset from, DateTimeOffset until, CancellationToken ct);
    public Task<List<ChildReleased>> ListForGuardianAsync(
    Guid userId, DateTimeOffset from, DateTimeOffset until, CancellationToken ct);
}
