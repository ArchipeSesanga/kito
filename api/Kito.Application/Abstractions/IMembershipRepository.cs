using Kito.Application.Contracts;
using Kito.Domain;

namespace Kito.Application.Abstractions;

public interface IMembershipRepository
{
    Task<List<Role>> ListRolesAsync(Guid userId, Guid centreId, CancellationToken ct);
    Task<List<MyMembership>> ListForUserAsync(Guid userId, CancellationToken ct);
    Task<bool> IsPractitionerAsync(Guid userId, Guid centreId, CancellationToken ct);

    /// <summary>True only if every child exists and is at a centre where this user teaches.</summary>
    Task<bool> TeachesAllAsync(Guid userId, IReadOnlyCollection<Guid> childIds, CancellationToken ct);
}
