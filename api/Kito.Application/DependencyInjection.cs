using Kito.Application.Services;
using Microsoft.Extensions.DependencyInjection;

namespace Kito.Application;

public static class DependencyInjection
{
    // One service per area of the app. Each request gets its own.
    public static IServiceCollection AddApplication(this IServiceCollection services) => services
        .AddScoped<AttendanceService>()
        .AddScoped<ChildService>()
        .AddScoped<CollectorService>()
        .AddScoped<ManageService>()
        .AddScoped<MeService>()
        .AddScoped<MessageService>()
        .AddScoped<PickupCodeService>()
        .AddScoped<ReleaseService>()
        .AddScoped<SyncService>();
}
