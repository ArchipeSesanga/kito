using Kito.Application.Contracts;
using Kito.Domain;

namespace Kito.Application.Abstractions;

public interface IUserRepository
{
    /// <summary>Null means the login has no Kito account yet (or there is no login id).</summary>
    Task<User?> FindByFirebaseUidAsync(string? firebaseUid, CancellationToken ct);

    /// <summary>Exact email or App ID, verified people only.</summary>
    Task<User?> FindVerifiedAsync(string emailOrAppId, Guid excludingUserId, CancellationToken ct);

    /// <summary>Saves nothing if the login, email or App ID is already used.</summary>
    Task AddIfNewAsync(User user, CancellationToken ct);

    Task<bool> IsAppIdTakenAsync(string appId, CancellationToken ct);

    Task<bool> ExistsAsync(Guid userId, CancellationToken ct);

    /// <summary>
    /// Everyone, sorted by name, with their roles and number of children at this centre.
    /// The search (small letters) matches part of a name or App ID.
    /// </summary>
    Task<List<CentreUser>> ListForCentreAsync(
        Guid centreId, string? search, UserFilter filter, int skip, int take, CancellationToken ct);
}
