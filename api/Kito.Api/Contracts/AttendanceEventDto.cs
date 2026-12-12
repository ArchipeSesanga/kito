using Kito.Api.Domain;

namespace Kito.Api.Contracts;

// What the phone sends for one check-in or check-out
public record AttendanceEventDto(
    Guid Id,
    Guid ChildId,
    AttendanceType Type,
    DateTimeOffset OccurredAt,
    string DeviceId);