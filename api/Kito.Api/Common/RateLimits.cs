using System.Security.Claims;
using System.Threading.RateLimiting;
using Microsoft.AspNetCore.RateLimiting;

namespace Kito.Api.Common;

// Limits on how often one user may call a route
public static class RateLimits
{
    public const string CollectorLookup = "collector-lookup";

    public static void Configure(RateLimiterOptions options)
    {
        // 429 = "too many requests". UseStatusCodePages turns it into problem+json.
        options.RejectionStatusCode = StatusCodes.Status429TooManyRequests;

        // Each logged-in user gets their own counter: 10 calls, then wait for the next minute.
        // This stops someone from testing lots of email addresses to see who uses Kito.
        options.AddPolicy(CollectorLookup, http => RateLimitPartition.GetFixedWindowLimiter(
            http.User.FindFirstValue("user_id") ?? "",
            _ => new FixedWindowRateLimiterOptions { PermitLimit = 10, Window = TimeSpan.FromMinutes(1) }));
    }
}
