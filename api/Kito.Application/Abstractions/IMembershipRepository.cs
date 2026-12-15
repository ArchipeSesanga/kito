using Kito.Application.Contracts;
using Kito.Domain;

namespace Kito.Application.Abstractions;

public interface IMembershipRepository
{
    Task<List<Role>> ListRolesAsync(Guid userId, Guid centreId, CancellationToken ct);
    Task<List<MyMembership>> ListForUserAsync(Guid userId, CancellationToken ct);
    Task<bool> IsPractitionerAsync(Guid userId, Guid centreId, CancellationToken ct);

    /// <summary>Saves nothing if the user already has this role here, even if sent twice at once.</summary>
    Task AddIfNewAsync(Guid userId, Guid centreId, Role role, CancellationToken ct);

    /// <summary>Does nothing if they don't have it.</summary>
    Task RemoveAsync(Guid userId, Guid centreId, Role role, CancellationToken ct);

    /// <summary>True only if every child exists and is at a centre where this user teaches.</summary>
    Task<bool> TeachesAllAsync(Guid userId, IReadOnlyCollection<Guid> childIds, CancellationToken ct);
}
