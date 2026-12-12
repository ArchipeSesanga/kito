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
}
