using Kito.Application.Abstractions;
using Kito.Application.Common;
using Kito.Application.Contracts;
using Kito.Domain;
using Microsoft.Extensions.Logging;

namespace Kito.Application.Services;

public class ReleaseService(
    IUserRepository users, IPickupCodeRepository codes, IReleaseRepository releaseStore,
    TimeProvider clock, ILogger<ReleaseService> log)
{
    public async Task<Result<List<ReleaseResult>>> UploadAsync(
        string? uid, IReadOnlyList<ReleaseDto> releases, CancellationToken ct)
    {
        var user = await users.FindByFirebaseUidAsync(uid, ct);
        if (user is null) return Error.NotFound;

        var results = new List<ReleaseResult>();
        foreach (var r in releases)
        {
            // The code must exist AND be for a centre where this teacher works
            var code = await codes.FindForPractitionerAsync(r.PickupCodeId, user.Id, ct);
            if (code is null) return Error.NotFound;

            var cancelled = code.CancelledAt is not null;

            // Try to save. It is skipped if:
            //  - this release id is already saved (same upload sent again), or
            //  - this code already has a release (someone else used it first)
            var saved = await releaseStore.TryAddAsync(new Release
            {
                Id = r.Id,
                PickupCodeId = code.Id,
                ChildId = code.ChildId,
                PractitionerUserId = user.Id,
                ReleasedAt = r.ReleasedAt,
                ReceivedAt = clock.GetUtcNow(),
                VerifiedOffline = r.VerifiedOffline,
                IdChecked = r.IdChecked,
                DeviceId = r.DeviceId,
                CodeWasCancelled = cancelled,
            }, ct);

            if (saved)
            {
                if (cancelled)
                    // ids only in logs, never names (POPIA)
                    log.LogWarning("Cancelled pickup code {CodeId} was used for release {ReleaseId}", code.Id, r.Id);
                results.Add(new ReleaseResult(r.Id, ReleaseOutcome.Saved, cancelled));
            }
            else
            {
                // Not saved: was it our own copy, or did someone else use the code first?
                var ours = await releaseStore.ExistsAsync(r.Id, ct);
                results.Add(new ReleaseResult(r.Id,
                    ours ? ReleaseOutcome.AlreadySaved : ReleaseOutcome.CodeAlreadyUsed, cancelled));
                if (!ours)
                    log.LogWarning("Pickup code {CodeId} used twice; second release {ReleaseId} refused", code.Id, r.Id);
            }
        }

        return results;
    }
}
