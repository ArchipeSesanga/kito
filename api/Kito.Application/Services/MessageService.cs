using Kito.Application.Abstractions;
using Kito.Application.Common;
using Kito.Application.Contracts;
using Kito.Domain;
using Microsoft.Extensions.Logging;

namespace Kito.Application.Services;

/// <summary>Messages from Kito to its users. Staff write them, and the person they are for reads them.</summary>
public class MessageService(
    IUserRepository users, IMembershipRepository memberships, IMessageRepository messages,
    TimeProvider clock, ILogger<MessageService> log)
{
    public const int MaxLength = 1000;
    public const int ListSize = 100;

    public async Task<Result> SendAsync(string? uid, Guid centreId, SendMessageRequest req, CancellationToken ct)
    {
        var sender = await users.FindByFirebaseUidAsync(uid, ct);
        if (sender is null) return Error.NotFound;
        var roles = await memberships.ListRolesAsync(sender.Id, centreId, ct);
        if (!roles.Contains(Role.Practitioner) && !roles.Contains(Role.Admin)) return Error.NotFound;

        var text = req.Text.Trim();
        if (req.Id == Guid.Empty) return Error.Invalid("Send a new id for the message.");
        if (text.Length is 0 or > MaxLength)
            return Error.Invalid($"The message must be 1 to {MaxLength} characters.");
        if (!await users.ExistsAsync(req.ToUserId, ct)) return Error.NotFound;

        await messages.AddIfNewAsync(new Message
        {
            Id = req.Id,
            CentreId = centreId,
            RecipientUserId = req.ToUserId,
            SenderUserId = sender.Id,
            Text = text,
            SentAt = clock.GetUtcNow(),
        }, ct);

        // ids only in logs, never the text (POPIA)
        log.LogInformation("Staff {StaffId} sent message {MessageId} to user {UserId} from centre {CentreId}",
                           sender.Id, req.Id, req.ToUserId, centreId);
        return Result.Success;
    }

    public async Task<Result<List<MyMessage>>> ListMineAsync(string? uid, CancellationToken ct)
    {
        var user = await users.FindByFirebaseUidAsync(uid, ct);
        if (user is null) return Error.NotFound;

        return await messages.ListForRecipientAsync(user.Id, ListSize, ct);
    }

    public async Task<Result> MarkReadAsync(string? uid, ReadMessagesRequest req, CancellationToken ct)
    {
        var user = await users.FindByFirebaseUidAsync(uid, ct);
        if (user is null) return Error.NotFound;
        if (req.Ids.Count > ListSize) return Error.Invalid($"Send at most {ListSize} ids.");

        await messages.MarkReadAsync(user.Id, req.Ids, clock.GetUtcNow(), ct);
        return Result.Success;
    }
}
