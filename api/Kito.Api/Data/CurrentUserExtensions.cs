using System.Security.Claims;
using Kito.Api.Domain;
using Microsoft.EntityFrameworkCore;

namespace Kito.Api.Data;

public static class CurrentUserExtensions
{
    /// <summary>
    /// Finds the Kito user behind the Firebase login.
    /// Null means the login is valid but has no Kito account yet (see POST /api/v1/me).
    /// </summary>
    public static Task<User?> CurrentUserAsync(this KitoDbContext db, ClaimsPrincipal principal, CancellationToken ct)
    {
        var uid = principal.FindFirst("user_id")?.Value;
        return uid is null
            ? Task.FromResult<User?>(null)
            : db.Users.SingleOrDefaultAsync(u => u.FirebaseUid == uid, ct);
    }
}