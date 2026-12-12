using Kito.Infrastructure.Persistence;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.AspNetCore.TestHost;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.DependencyInjection.Extensions;
using Testcontainers.PostgreSql;

public class KitoApiFactory : WebApplicationFactory<Program>, IAsyncLifetime
{
    // A throwaway Postgres, same version as compose.yaml
    private readonly PostgreSqlContainer _db = new PostgreSqlBuilder("postgres:17.6")
        .Build();

    public async Task InitializeAsync()
    {
        await _db.StartAsync();
        using var scope = Services.CreateScope();
        await scope.ServiceProvider.GetRequiredService<KitoDbContext>().Database.MigrateAsync();
    }

    public new async Task DisposeAsync() => await _db.DisposeAsync();

    protected override void ConfigureWebHost(IWebHostBuilder builder)
    {
        builder.UseSetting("PickupCodes:PrivateKeyPem",
        System.Security.Cryptography.ECDsa.Create(System.Security.Cryptography.ECCurve.NamedCurves.nistP256)
        .ExportECPrivateKeyPem());

        builder.ConfigureTestServices(services =>
        {
            // Use the test database instead of your laptop's database
            services.RemoveAll<DbContextOptions<KitoDbContext>>();
            services.AddDbContext<KitoDbContext>(o => o.UseNpgsql(_db.GetConnectionString()));

            // Use the pretend login instead of Firebase
            services.AddAuthentication(TestAuth.SchemeName)
                .AddScheme<AuthenticationSchemeOptions, TestAuth>(TestAuth.SchemeName, _ => { });
            services.PostConfigure<AuthenticationOptions>(o =>
            {
                o.DefaultAuthenticateScheme = TestAuth.SchemeName;
                o.DefaultChallengeScheme = TestAuth.SchemeName;
            });
        });
    }
}