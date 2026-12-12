using System.Security.Claims;
using Kito.Api.Domain;
using Microsoft.EntityFrameworkCore;

namespace Kito.Api.Data;

public static class CurrentUserExtensions
{
    // Finds the Kito user behind the Firebase login
    public static Task<User?> CurrentUserAsync(this KitoDbContext db, ClaimsPrincipal principal, CancellationToken ct)
    {
        var uid = principal.FindFirst("user_id")?.Value;
        return uid is null
            ? Task.FromResult<User?>(null)
            : db.Users.SingleOrDefaultAsync(u => u.FirebaseUid == uid, ct);
    }
}