using Kito.Domain;

namespace Kito.Application.Contracts;

/// <summary>One check-in or check-out, as the phone sends it.</summary>
/// <param name="Id">Made on the phone. Reuse it when retrying, so it is saved only once.</param>
/// <param name="ChildId">The child who arrived or left.</param>
/// <param name="Type">CheckIn or CheckOut.</param>
/// <param name="OccurredAt">When it happened, by the phone's clock.</param>
/// <param name="DeviceId">Which phone recorded it.</param>
public record AttendanceEventDto(
    Guid Id,
    Guid ChildId,
    AttendanceType Type,
    DateTimeOffset OccurredAt,
    string DeviceId);

/// <summary>The answer to an attendance upload.</summary>
/// <param name="Accepted">The event ids the server now has, including ones it had already.</param>
public record AttendanceUploadResponse(IReadOnlyList<Guid> Accepted);
