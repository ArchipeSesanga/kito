using System.Security.Cryptography;
using Kito.Domain;
using Kito.Infrastructure.PickupCodes;
using Microsoft.Extensions.Configuration;
using Microsoft.IdentityModel.JsonWebTokens;
using Microsoft.IdentityModel.Tokens;

public class PickupCodeSignerTests
{
    private static readonly ECDsa Key = ECDsa.Create(ECCurve.NamedCurves.nistP256);

    private static PickupCodeSigner MakeSigner() => new(new ConfigurationBuilder()
        .AddInMemoryCollection(new Dictionary<string, string?>
            { ["PickupCodes:PrivateKeyPem"] = Key.ExportECPrivateKeyPem() })
        .Build());

    private static PickupCode MakeCode() => new()
    {
        Id = Guid.NewGuid(), ChildId = Guid.NewGuid(), CentreId = Guid.NewGuid(),
        CollectorName = "Thandi Mokoena", BackupCode = "KT-TEST",
        ValidFrom = DateTimeOffset.UtcNow.AddMinutes(-5),
        ValidUntil = DateTimeOffset.UtcNow.AddHours(3),
        CreatedAt = DateTimeOffset.UtcNow,
    };

    private static async Task<TokenValidationResult> Check(string token) =>
        await new JsonWebTokenHandler().ValidateTokenAsync(token, new TokenValidationParameters
        {
            ValidIssuer = "kito",
            ValidateAudience = false,
            IssuerSigningKey = new ECDsaSecurityKey(ECDsa.Create(Key.ExportParameters(false))), // public part only
        });

    [Fact]
    public async Task A_real_code_passes_the_check()
    {
        var result = await Check(MakeSigner().Sign(MakeCode()));
        Assert.True(result.IsValid);
    }

    [Fact]
    public async Task An_edited_code_fails_the_check()
    {
        var token = MakeSigner().Sign(MakeCode());
        var parts = token.Split('.');
        // change one letter in the middle part (the details), like someone editing the QR
        var middle = parts[1].ToCharArray();
        middle[10] = middle[10] == 'A' ? 'B' : 'A';
        var tampered = $"{parts[0]}.{new string(middle)}.{parts[2]}";

        var result = await Check(tampered);
        Assert.False(result.IsValid);
    }
}