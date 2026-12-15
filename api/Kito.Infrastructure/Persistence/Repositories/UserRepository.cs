using Kito.Application.Abstractions;
using Kito.Application.Contracts;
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

    public Task<bool> ExistsAsync(Guid userId, CancellationToken ct) =>
        db.Users.AnyAsync(u => u.Id == userId, ct);

    public Task<List<CentreUser>> ListForCentreAsync(
        Guid centreId, string? search, UserFilter filter, int skip, int take, CancellationToken ct)
    {
        var query = db.Users.AsQueryable();

        // EF turns Contains into a database search, and keeps % and _ as plain characters
        if (search is not null)
            query = query.Where(u => u.DisplayName.ToLower().Contains(search) || u.AppId.Contains(search));

        var here = db.Memberships.Where(m => m.CentreId == centreId);
        query = filter switch
        {
            UserFilter.Parents => query.Where(u => here.Any(m => m.UserId == u.Id && m.Role == Role.Parent)),
            UserFilter.Staff => query.Where(u => here.Any(m => m.UserId == u.Id
                                                 && (m.Role == Role.Practitioner || m.Role == Role.Admin))),
            UserFilter.NotLinked => query.Where(u => !here.Any(m => m.UserId == u.Id)),
            _ => query,
        };

        return query
            .OrderBy(u => u.DisplayName).ThenBy(u => u.AppId)
            .Skip(skip).Take(take)
            .Select(u => new CentreUser(u.Id, u.DisplayName, u.AppId,
                here.Where(m => m.UserId == u.Id).OrderBy(m => m.Role).Select(m => m.Role.ToString()).ToList(),
                db.Guardians.Count(g => g.UserId == u.Id && g.Child.CentreId == centreId)))
            .ToListAsync(ct);
    }
}
