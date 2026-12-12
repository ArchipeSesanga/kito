using System.Net.Mail;
using Kito.Application.Abstractions;
using Kito.Application.Common;
using Kito.Application.Contracts;
using Kito.Domain;

namespace Kito.Application.Services;

public class CollectorService(
    IUserRepository users, IChildRepository children, ICollectorRepository collectors,
    IPickupCodeRepository codes, IUnitOfWork unitOfWork, TimeProvider clock)
{
    public async Task<Result<List<MyCollector>>> ListMineAsync(string? uid, CancellationToken ct)
    {
        var user = await users.FindByFirebaseUidAsync(uid, ct);
        if (user is null) return Error.NotFound;

        var mine = await collectors.ListForParentAsync(user.Id, ct);
        return mine.Select(ToResponse).ToList();
    }

    public async Task<Result<CollectorLookupResponse>> LookupAsync(
        string? uid, CollectorLookupRequest req, CancellationToken ct)
    {
        var parent = await FindParentAsync(uid, ct);
        if (parent is null) return Error.NotFound;

        var found = await FindVerifiedUserAsync(req.Query, parent.Id, ct);
        return new CollectorLookupResponse(found is not null, found?.DisplayName, found?.AppId);
    }

    public async Task<Result<MyCollector>> AddAsync(string? uid, CreateCollectorRequest req, CancellationToken ct)
    {
        var parent = await FindParentAsync(uid, ct);
        if (parent is null) return Error.NotFound;

        var appIdOrEmail = req.AppIdOrEmail?.Trim();
        var firstName = req.FirstName?.Trim();
        var lastName = req.LastName?.Trim();
        var email = req.Email?.Trim().ToLowerInvariant();

        var isKitoUser = !string.IsNullOrEmpty(appIdOrEmail);
        var hasDetails = !string.IsNullOrEmpty(firstName) || !string.IsNullOrEmpty(lastName) || !string.IsNullOrEmpty(email);
        if (isKitoUser == hasDetails)
            return Error.Invalid("Send either appIdOrEmail, or firstName, lastName and email.");

        if (isKitoUser)
        {
            var target = await FindVerifiedUserAsync(appIdOrEmail!, parent.Id, ct);
            if (target is null) return Error.NotFound;

            // "Thandi Mokoena" becomes first name "Thandi", last name "Mokoena"
            var names = target.DisplayName.Split(' ', 2, StringSplitOptions.RemoveEmptyEntries);
            await collectors.AddIfNewAsync(new Collector
            {
                Id = Guid.NewGuid(),
                ParentUserId = parent.Id,
                CollectorUserId = target.Id,
                FirstName = names[0],
                LastName = names.Length > 1 ? names[1] : "",
                Status = CollectorStatus.Pending,
                CreatedAt = clock.GetUtcNow(),
            }, ct);
            return ToResponse(await collectors.GetActiveByUserAsync(parent.Id, target.Id, ct));
        }

        if (firstName is not { Length: > 0 and <= 100 } || lastName is not { Length: > 0 and <= 100 })
            return Error.Invalid("First and last name must be 1 to 100 characters.");
        if (!MailAddress.TryCreate(email, out var address) || address.Address != email)
            return Error.Invalid("That email address is not valid.");

        await collectors.AddIfNewAsync(new Collector
        {
            Id = Guid.NewGuid(),
            ParentUserId = parent.Id,
            FirstName = firstName,
            LastName = lastName,
            Email = email,
            Status = CollectorStatus.EmailOnly,
            CreatedAt = clock.GetUtcNow(),
        }, ct);
        return ToResponse(await collectors.GetActiveByEmailAsync(parent.Id, email, ct));
    }

    public async Task<Result> RemoveAsync(string? uid, Guid id, CancellationToken ct)
    {
        var user = await users.FindByFirebaseUidAsync(uid, ct);
        if (user is null) return Error.NotFound;

        var collector = await collectors.FindForParentAsync(id, user.Id, ct);
        if (collector is null) return Error.NotFound;

        var now = clock.GetUtcNow();
        // We keep the row, so we can still see who was allowed to collect in the past
        collector.RemovedAt ??= now;

        // Cancel their codes that could still be used. Used codes stay as they are.
        foreach (var code in await codes.ListUsableByCollectorAsync(id, now, ct)) code.CancelledAt = now;

        await unitOfWork.SaveChangesAsync(ct); // one transaction: both happen, or neither
        return Result.Success;
    }

    public async Task<Result<List<CollectorRequestResponse>>> ListRequestsAsync(string? uid, CancellationToken ct)
    {
        var user = await users.FindByFirebaseUidAsync(uid, ct);
        if (user is null) return Error.NotFound;

        return await collectors.ListPendingRequestsAsync(user.Id, ct);
    }

    public Task<Result> AcceptAsync(string? uid, Guid id, CancellationToken ct) =>
        AnswerAsync(uid, id, CollectorStatus.Accepted, ct);

    public Task<Result> DeclineAsync(string? uid, Guid id, CancellationToken ct) =>
        AnswerAsync(uid, id, CollectorStatus.Declined, ct);

    private async Task<Result> AnswerAsync(string? uid, Guid id, CollectorStatus answer, CancellationToken ct)
    {
        var user = await users.FindByFirebaseUidAsync(uid, ct);
        if (user is null) return Error.NotFound;

        // Only the invited person can answer
        var request = await collectors.FindRequestAsync(id, user.Id, ct);
        if (request is null) return Error.NotFound;

        if (request.Status == answer) return Result.Success;   // the phone sent it twice
        if (request.Status != CollectorStatus.Pending)
            return Error.Conflict("Already answered", "You have already answered this request.");

        request.Status = answer;
        await unitOfWork.SaveChangesAsync(ct);
        return Result.Success;
    }

    // A "parent" here is anyone who has at least one child
    private async Task<User?> FindParentAsync(string? uid, CancellationToken ct)
    {
        var user = await users.FindByFirebaseUidAsync(uid, ct);
        if (user is null) return null;
        return await children.HasChildrenAsync(user.Id, ct) ? user : null;
    }

    // Exact match only. Unverified people and yourself count as "not found".
    private Task<User?> FindVerifiedUserAsync(string query, Guid myId, CancellationToken ct) =>
        // emails and App IDs are saved in small letters
        users.FindVerifiedAsync(query.Trim().ToLowerInvariant(), myId, ct);

    private static MyCollector ToResponse(Collector c) => new(c.Id, c.FirstName, c.LastName, c.Status.ToString());
}
