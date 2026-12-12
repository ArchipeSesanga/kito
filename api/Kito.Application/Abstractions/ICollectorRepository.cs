using Kito.Application.Contracts;
using Kito.Domain;

namespace Kito.Application.Abstractions;

/// <summary>"Active" means the parent has not removed them.</summary>
public interface ICollectorRepository
{
    /// <summary>Active collectors, sorted by name.</summary>
    Task<List<Collector>> ListForParentAsync(Guid parentId, CancellationToken ct);

    /// <summary>Saves nothing if the parent already has this person, even if sent twice at once.</summary>
    Task AddIfNewAsync(Collector collector, CancellationToken ct);

    Task<Collector> GetActiveByUserAsync(Guid parentId, Guid collectorUserId, CancellationToken ct);
    Task<Collector> GetActiveByEmailAsync(Guid parentId, string email, CancellationToken ct);
    Task<Collector?> FindActiveForParentAsync(Guid id, Guid parentId, CancellationToken ct);

    /// <summary>Includes removed ones.</summary>
    Task<Collector?> FindForParentAsync(Guid id, Guid parentId, CancellationToken ct);

    Task<Collector?> FindRequestAsync(Guid id, Guid invitedUserId, CancellationToken ct);
    Task<List<CollectorRequestResponse>> ListPendingRequestsAsync(Guid invitedUserId, CancellationToken ct);
}
