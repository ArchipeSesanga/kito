namespace Kito.Api.Contracts;

// What the parent sends. Times are South African time.
// CollectorId empty = the parent collects themselves.
public record CreatePickupCodeRequest(Guid ChildId, Guid? CollectorId, DateOnly Date, TimeOnly From, TimeOnly Until);

// What the parent's app gets back
public record PickupCodeResponse(Guid Id, string QrToken, string BackupCode, string CollectorName,
                                 DateTimeOffset ValidFrom, DateTimeOffset ValidUntil);

// What the teacher's phone downloads at every sync
public record CancelledCodesResponse(IReadOnlyList<Guid> CancelledCodeIds, DateTimeOffset AsOf);