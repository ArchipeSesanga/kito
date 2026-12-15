using Kito.Application.Contracts;
using Kito.Domain;

namespace Kito.Application.Abstractions;

public interface IMessageRepository
{
    /// <summary>Saves nothing if a message with this id exists, even if sent twice at once.</summary>
    Task AddIfNewAsync(Message message, CancellationToken ct);

    /// <summary>Newest first.</summary>
    Task<List<MyMessage>> ListForRecipientAsync(Guid userId, int take, CancellationToken ct);

    /// <summary>Only this person's messages, and only those not read yet.</summary>
    Task MarkReadAsync(Guid userId, IReadOnlyCollection<Guid> ids, DateTimeOffset readAt, CancellationToken ct);
}
