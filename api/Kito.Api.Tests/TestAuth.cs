using System.Security.Claims;
using System.Text.Encodings.Web;
using Microsoft.AspNetCore.Authentication;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;

// Pretend login: the test says who it is with the "X-Test-User" header
public class TestAuth(IOptionsMonitor<AuthenticationSchemeOptions> options, ILoggerFactory logger, UrlEncoder encoder)
    : AuthenticationHandler<AuthenticationSchemeOptions>(options, logger, encoder)
{
    public const string SchemeName = "Test";

    protected override Task<AuthenticateResult> HandleAuthenticateAsync()
    {
        if (!Request.Headers.TryGetValue("X-Test-User", out var uid))
            return Task.FromResult(AuthenticateResult.NoResult());

        // Firebase puts the user's id in a claim called "user_id", so we copy that
        var identity = new ClaimsIdentity([new Claim("user_id", uid.ToString())], SchemeName);

        // Optional email, under the same claim name ASP.NET gives a real Firebase token
        if (Request.Headers.TryGetValue("X-Test-Email", out var email))
            identity.AddClaim(new Claim(ClaimTypes.Email, email.ToString()));

        // Firebase's "has this person clicked the link in the email?" claim: "true" or "false"
        if (Request.Headers.TryGetValue("X-Test-Email-Verified", out var verified))
            identity.AddClaim(new Claim("email_verified", verified.ToString()));

        return Task.FromResult(AuthenticateResult.Success(
            new AuthenticationTicket(new ClaimsPrincipal(identity), SchemeName)));
    }
}