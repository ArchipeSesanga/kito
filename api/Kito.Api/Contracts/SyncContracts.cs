namespace Kito.Api.Contracts;

// Everything the teacher's phone needs to keep working without signal
public record CentreSyncResponse(DateTimeOffset ServerTime,
                                 IReadOnlyList<SyncChild> Children,
                                 IReadOnlyList<Guid> CancelledPickupCodeIds);

// Where is this child today?
public enum TodayStatus { NotHere, In, GoneHome }

// LastEventAt is today's latest check-in or check-out (empty if there is none today)
public record SyncChild(Guid Id, string FirstName, string LastName, Guid ClassGroupId, string ClassName,
                        TodayStatus TodayStatus, DateTimeOffset? LastEventAt);
