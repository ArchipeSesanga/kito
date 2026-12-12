using Kito.Application.Abstractions;
using Kito.Domain;
using Microsoft.EntityFrameworkCore;

namespace Kito.Infrastructure.Persistence.Repositories;

public class UserRepository(KitoDbContext db) : IUserRepository
{
    public Task<User?> FindByFirebaseUidAsync(string? firebaseUid, CancellationToken ct) =>
        firebaseUid is null
            ? Task.FromResult<User?>(null)
            : db.Users.SingleOrDefaultAsync(u => u.FirebaseUid == firebaseUid, ct);

    public Task<User?> FindVerifiedAsync(string emailOrAppId, Guid excludingUserId, CancellationToken ct) =>
        db.Users.SingleOrDefaultAsync(u =>
            u.Id != excludingUserId && u.EmailVerified && (u.Email == emailOrAppId || u.AppId == emailOrAppId), ct);

    public Task AddIfNewAsync(User user, CancellationToken ct) =>
        db.Database.ExecuteSqlInterpolatedAsync($"""
            INSERT INTO "Users" ("Id", "FirebaseUid", "Email", "EmailVerified", "DisplayName", "AppId")
            VALUES ({user.Id}, {user.FirebaseUid}, {user.Email}, {user.EmailVerified}, {user.DisplayName}, {user.AppId})
            ON CONFLICT DO NOTHING
            """, ct);

    public Task<bool> IsAppIdTakenAsync(string appId, CancellationToken ct) =>
        db.Users.AnyAsync(u => u.AppId == appId, ct);
}
