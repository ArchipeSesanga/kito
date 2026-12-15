using Kito.Application.Abstractions;
using Kito.Application.Contracts;
using Kito.Domain;
using Microsoft.EntityFrameworkCore;

namespace Kito.Infrastructure.Persistence.Repositories;

public class MessageRepository(KitoDbContext db) : IMessageRepository
{
    public Task AddIfNewAsync(Message m, CancellationToken ct) =>
        db.Database.ExecuteSqlInterpolatedAsync($"""
            INSERT INTO "Messages" ("Id", "CentreId", "RecipientUserId", "SenderUserId", "Text", "SentAt")
            VALUES ({m.Id}, {m.CentreId}, {m.RecipientUserId}, {m.SenderUserId}, {m.Text}, {m.SentAt})
            ON CONFLICT DO NOTHING
            """, ct);

    public Task<List<MyMessage>> ListForRecipientAsync(Guid userId, int take, CancellationToken ct) =>
        db.Messages
            .Where(m => m.RecipientUserId == userId)
            .OrderByDescending(m => m.SentAt)
            .Take(take)
            .Select(m => new MyMessage(m.Id, m.Text, m.SentAt, m.ReadAt != null))
            .ToListAsync(ct);

    public Task MarkReadAsync(Guid userId, IReadOnlyCollection<Guid> ids, DateTimeOffset readAt, CancellationToken ct) =>
        db.Messages
            .Where(m => m.RecipientUserId == userId && m.ReadAt == null && ids.Contains(m.Id))
            .ExecuteUpdateAsync(s => s.SetProperty(m => m.ReadAt, readAt), ct);
}
