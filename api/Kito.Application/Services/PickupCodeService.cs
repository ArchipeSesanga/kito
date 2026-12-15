using Kito.Application.Abstractions;
using Kito.Application.Common;
using Kito.Application.Contracts;
using Kito.Domain;

namespace Kito.Application.Services;

public class PickupCodeService(
    IUserRepository users, IChildRepository children, ICollectorRepository collectors,
    IPickupCodeRepository codes, IReleaseRepository releases, IMembershipRepository memberships,
    IPickupCodeSigner signer, IUnitOfWork unitOfWork, TimeProvider clock)
{
    public async Task<Result<PickupCodeResponse>> CreateAsync(
        string? uid, CreatePickupCodeRequest req, CancellationToken ct)
    {
        var user = await users.FindByFirebaseUidAsync(uid, ct);
        if (user is null) return Error.NotFound;

        // Only this child's parent can do this
        var child = await children.FindForGuardianAsync(req.ChildId, user.Id, ct);
        if (child is null) return Error.NotFound;

        // Check the times make sense
        if (req.Until <= req.From)
            return Error.Invalid("The pickup window must end after it starts.");
        if (req.Date < SaTime.Today(clock))
            return Error.Invalid("The pickup date can't be in the past.");
        if (SaTime.ToUtc(req.Date, req.Until) <= clock.GetUtcNow())
            return Error.Invalid("That time has already passed today. Choose a later end time.");

        // Who collects? Either the parent, or one of THEIR collectors who said yes
        string collectorName;
        if (req.CollectorId is null)
        {
            collectorName = user.DisplayName;
        }
        else
        {
            var collector = await collectors.FindActiveForParentAsync(req.CollectorId.Value, user.Id, ct);
            if (collector is null) return Error.NotFound;
            if (!collector.CanReceivePickupCodes())
                return Error.Conflict("Collector has not accepted yet",
                                      "This person must accept the request before you can send them a code.");
            collectorName = collector.FullName();
        }

        var code = new PickupCode
        {
            Id = Guid.NewGuid(),
            ChildId = child.Id,
            CentreId = child.CentreId,
            CollectorId = req.CollectorId,
            CollectorName = collectorName,
            BackupCode = PickupCode.NewBackupCode(),
            ValidFrom = SaTime.ToUtc(req.Date, req.From),
            ValidUntil = SaTime.ToUtc(req.Date, req.Until),
            CreatedByUserId = user.Id,
            CreatedAt = clock.GetUtcNow(),
        };
        codes.Add(code);
        await unitOfWork.SaveChangesAsync(ct);

        return new PickupCodeResponse(code.Id, signer.Sign(code), code.BackupCode,
                                      code.CollectorName, code.ValidFrom, code.ValidUntil);
    }

    public async Task<Result<List<MyPickupCode>>> ListMineAsync(string? uid, CancellationToken ct)
    {
        var user = await users.FindByFirebaseUidAsync(uid, ct);
        if (user is null) return Error.NotFound;

        var usable = await codes.ListUsableForUserAsync(user.Id, clock.GetUtcNow(), ct);

        // The QR text is signed again from the saved code, so the phone never has to keep it
        return usable.Select(c => new MyPickupCode(
            c.Id, c.ChildId, c.Child.FirstName, c.Centre.Name, c.CollectorName,
            YouCollect: c.CollectorId is null || c.Collector!.CollectorUserId == user.Id,
            signer.Sign(c), c.BackupCode, c.ValidFrom, c.ValidUntil)).ToList();
    }

    public async Task<Result> CancelAsync(string? uid, Guid id, CancellationToken ct)
    {
        var user = await users.FindByFirebaseUidAsync(uid, ct);
        if (user is null) return Error.NotFound;

        var code = await codes.FindForGuardianAsync(id, user.Id, ct);
        if (code is null) return Error.NotFound;

        if (await releases.IsCodeUsedAsync(id, ct))
            return Error.Conflict("Already used", "The child was already collected with this code.");

        code.CancelledAt ??= clock.GetUtcNow();
        await unitOfWork.SaveChangesAsync(ct);
        return Result.Success;
    }

    public async Task<Result<CancelledCodesResponse>> ListCancelledAsync(string? uid, Guid centreId, CancellationToken ct)
    {
        var user = await users.FindByFirebaseUidAsync(uid, ct);
        if (user is null) return Error.NotFound;

        if (!await memberships.IsPractitionerAsync(user.Id, centreId, ct)) return Error.NotFound;

        var now = clock.GetUtcNow();
        return new CancelledCodesResponse(await codes.ListCancelledIdsAsync(centreId, now, ct), now);
    }
}
