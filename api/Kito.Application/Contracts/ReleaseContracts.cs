namespace Kito.Application.Contracts;

/// <summary>One hand-over of a child, as the teacher's phone sends it.</summary>
/// <param name="Id">Made on the phone. Reuse it when retrying, so it is saved only once.</param>
/// <param name="PickupCodeId">The code that was used.</param>
/// <param name="ReleasedAt">When the child left, by the phone's clock.</param>
/// <param name="VerifiedOffline">True if the phone checked the code without signal.</param>
/// <param name="IdChecked">True if the teacher checked the collector's ID document.</param>
/// <param name="DeviceId">Which phone recorded it.</param>
public record ReleaseDto(Guid Id, Guid PickupCodeId, DateTimeOffset ReleasedAt,
                         bool VerifiedOffline, bool IdChecked, string DeviceId);

/// <summary>What happened to a release: Saved, AlreadySaved or CodeAlreadyUsed.</summary>
public enum ReleaseOutcome { Saved, AlreadySaved, CodeAlreadyUsed }

/// <summary>The result for one release.</summary>
/// <param name="Id">The release id you sent.</param>
/// <param name="Outcome">Saved, AlreadySaved or CodeAlreadyUsed.</param>
/// <param name="CodeWasCancelled">True if the parent had cancelled this code.</param>
public record ReleaseResult(Guid Id, ReleaseOutcome Outcome, bool CodeWasCancelled);
