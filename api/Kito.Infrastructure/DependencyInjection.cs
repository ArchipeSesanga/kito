using Kito.Application.Abstractions;
using Kito.Infrastructure.Persistence;
using Kito.Infrastructure.Persistence.Repositories;
using Kito.Infrastructure.PickupCodes;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;

namespace Kito.Infrastructure;

public static class DependencyInjection
{
    // Connects the interfaces in Kito.Application to PostgreSQL and the signing key
    public static IServiceCollection AddInfrastructure(this IServiceCollection services, IConfiguration configuration)
    {
        services.AddDbContext<KitoDbContext>(options =>
            options.UseNpgsql(configuration.GetConnectionString("DefaultConnection")));

        services.AddScoped<IUnitOfWork, UnitOfWork>()
            .AddScoped<IUserRepository, UserRepository>()
            .AddScoped<IChildRepository, ChildRepository>()
            .AddScoped<IClassGroupRepository, ClassGroupRepository>()
            .AddScoped<IMembershipRepository, MembershipRepository>()
            .AddScoped<ICollectorRepository, CollectorRepository>()
            .AddScoped<IPickupCodeRepository, PickupCodeRepository>()
            .AddScoped<IAttendanceRepository, AttendanceRepository>()
            .AddScoped<IReleaseRepository, ReleaseRepository>()
            .AddScoped<IMessageRepository, MessageRepository>();

        services.AddSingleton<IPickupCodeSigner, PickupCodeSigner>();

        return services;
    }
}
