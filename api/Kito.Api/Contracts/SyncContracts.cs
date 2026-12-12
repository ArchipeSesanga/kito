namespace Kito.Api.Contracts;

/// <summary>Everything a teacher's phone needs to keep working without signal.</summary>
/// <param name="ServerTime">When this was made, in UTC.</param>
/// <param name="Children">All children at the centre, sorted by name.</param>
/// <param name="CancelledPickupCodeIds">Pickup codes the phone must refuse.</param>
public record CentreSyncResponse(DateTimeOffset ServerTime,
                                 IReadOnlyList<SyncChild> Children,
                                 IReadOnlyList<Guid> CancelledPickupCodeIds);

/// <summary>Where a child is today: NotHere, In or GoneHome.</summary>
public enum TodayStatus { NotHere, In, GoneHome }

/// <summary>One child and where they are today.</summary>
/// <param name="Id">The child's id.</param>
/// <param name="FirstName">First name.</param>
/// <param name="LastName">Last name.</param>
/// <param name="ClassGroupId">The child's class.</param>
/// <param name="ClassName">The class name.</param>
/// <param name="TodayStatus">NotHere, In or GoneHome.</param>
/// <param name="LastEventAt">Today's latest check-in, check-out or release. Empty if there is none today.</param>
public record SyncChild(Guid Id, string FirstName, string LastName, Guid ClassGroupId, string ClassName,
                        TodayStatus TodayStatus, DateTimeOffset? LastEventAt);
