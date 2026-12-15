using Kito.Application.Contracts;
using Kito.Domain;

namespace Kito.Application.Abstractions;

public record ChildOverview(Guid CentreId, string FirstName, string LastName, string CentreName, string ClassName);

public record RosterChild(Guid Id, string FirstName, string LastName, Guid ClassGroupId, string ClassName);

public interface IChildRepository
{
    Task<ChildOverview?> FindOverviewAsync(Guid childId, CancellationToken ct);
    Task<Child?> FindForGuardianAsync(Guid childId, Guid userId, CancellationToken ct);
    Task<bool> IsGuardianAsync(Guid childId, Guid userId, CancellationToken ct);
    Task<bool> HasChildrenAsync(Guid userId, CancellationToken ct);
    Task<List<MyChild>> ListForGuardianAsync(Guid userId, CancellationToken ct);

    /// <summary>Everyone at the centre, sorted by name.</summary>
    Task<List<RosterChild>> ListByCentreAsync(Guid centreId, CancellationToken ct);

    /// <summary>Oldest due date first.</summary>
    Task<List<ChildFee>> ListFeesAsync(Guid childId, CancellationToken ct);

    /// <summary>Null if there is no child with this id anywhere.</summary>
    Task<Guid?> FindCentreIdAsync(Guid childId, CancellationToken ct);

    /// <summary>Null if the child is not at this centre.</summary>
    Task<FamilyChild?> FindAtCentreAsync(Guid childId, Guid centreId, CancellationToken ct);

    /// <summary>Saves nothing if this id is already saved, even if sent twice at once.</summary>
    Task AddIfNewAsync(Child child, CancellationToken ct);

    /// <summary>Saves nothing if they are linked already.</summary>
    Task AddGuardianIfNewAsync(Guid childId, Guid userId, CancellationToken ct);

    /// <summary>Unlinks this parent from their children at this centre. The children stay.</summary>
    Task RemoveGuardianLinksAsync(Guid userId, Guid centreId, CancellationToken ct);

    /// <summary>Parents at the centre, sorted by name, each with their children here.</summary>
    Task<List<Family>> ListFamiliesAsync(Guid centreId, CancellationToken ct);
}
