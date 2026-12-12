namespace Kito.Api.Contracts;

// What the teacher's phone sends from its outbox for one release
public record ReleaseDto(Guid Id, Guid PickupCodeId, DateTimeOffset ReleasedAt,
                         bool VerifiedOffline, bool IdChecked, string DeviceId);

// What happened to each release the phone sent
public enum ReleaseOutcome { Saved, AlreadySaved, CodeAlreadyUsed }

public record ReleaseResult(Guid Id, ReleaseOutcome Outcome, bool CodeWasCancelled);