using System.Security.Claims;
using System.Security.Cryptography;
using Kito.Application.Abstractions;
using Kito.Domain;
using Microsoft.Extensions.Configuration;
using Microsoft.IdentityModel.JsonWebTokens;
using Microsoft.IdentityModel.Tokens;

namespace Kito.Infrastructure.PickupCodes;

/// <summary>
/// Makes the signed text (a JWT, ES256) that goes inside the QR code.
/// The teacher's app holds the matching public key, so it can check a code with no signal.
/// Changing the private key or a claim name means the app must change too (docs/decisions/0003).
/// </summary>
public class PickupCodeSigner : IPickupCodeSigner
{
    private readonly SigningCredentials _credentials;

    public PickupCodeSigner(IConfiguration config)
    {
        var pem = config["PickupCodes:PrivateKeyPem"]
            ?? throw new InvalidOperationException("PickupCodes:PrivateKeyPem is not set");
        var key = ECDsa.Create();
        key.ImportFromPem(pem);
        _credentials = new SigningCredentials(new ECDsaSecurityKey(key), SecurityAlgorithms.EcdsaSha256);
    }

    public string Sign(PickupCode code) => new JsonWebTokenHandler().CreateToken(new SecurityTokenDescriptor
    {
        Issuer = "kito",
        NotBefore = code.ValidFrom.UtcDateTime,
        Expires = code.ValidUntil.UtcDateTime,
        IssuedAt = code.CreatedAt.UtcDateTime,
        Claims = new Dictionary<string, object>
        {
            ["jti"] = code.Id.ToString(),        // the code's id, used to block reuse
            ["child"] = code.ChildId.ToString(),
            ["centre"] = code.CentreId.ToString(),
            ["collector"] = code.CollectorName,  // the teacher checks this name (and the ID)
        },
        SigningCredentials = _credentials,
    });
}