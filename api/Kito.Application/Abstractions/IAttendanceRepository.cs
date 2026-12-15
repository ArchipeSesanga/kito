using Kito.Domain;

namespace Kito.Application.Abstractions;

public record AttendanceRecord(Guid ChildId, AttendanceType Type, DateTimeOffset OccurredAt);

public interface IAttendanceRepository
{
    /// <summary>Saves nothing if this event id is already saved.</summary>
    Task AddIfNewAsync(AttendanceEvent attendance, CancellationToken ct);

    /// <summary>Newest first.</summary>
    Task<List<AttendanceRecord>> ListForChildAsync(Guid childId, DateTimeOffset from, CancellationToken ct);

    /// <summary>Oldest first.</summary>
    Task<List<AttendanceRecord>> ListForCentreAsync(Guid centreId, DateTimeOffset from, DateTimeOffset until, CancellationToken ct);

    public Task<List<AttendanceRecord>> ListForGuardianAsync(
    Guid userId, DateTimeOffset from, DateTimeOffset until, CancellationToken ct);
}
