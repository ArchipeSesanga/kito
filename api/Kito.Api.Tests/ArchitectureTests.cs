using System.Reflection;
using Kito.Application.Services;
using Kito.Domain;

// Keeps the layers honest: dependencies only point inwards, towards the domain
public class ArchitectureTests
{
    private static IEnumerable<string> References(Assembly assembly) =>
        assembly.GetReferencedAssemblies().Select(a => a.Name!);

    [Fact]
    public void Domain_depends_on_nothing_but_dotnet() =>
        Assert.All(References(typeof(Child).Assembly), name => Assert.StartsWith("System", name));

    [Fact]
    public void Application_knows_nothing_about_the_web_or_the_database() =>
        Assert.DoesNotContain(References(typeof(MeService).Assembly), name =>
            name.StartsWith("Microsoft.AspNetCore") || name.StartsWith("Microsoft.EntityFrameworkCore")
            || name.StartsWith("Npgsql") || name is "Kito.Infrastructure" or "Kito.Api");

    [Fact]
    public void Infrastructure_does_not_depend_on_the_api() =>
        Assert.DoesNotContain("Kito.Api",
            References(typeof(Kito.Infrastructure.DependencyInjection).Assembly));

    [Fact]
    public void Controllers_reach_the_database_only_through_the_application() =>
        Assert.DoesNotContain(
            typeof(Program).Assembly.GetTypes()
                .Where(t => t.Namespace == "Kito.Api.Controllers")
                .SelectMany(t => t.GetConstructors())
                .SelectMany(c => c.GetParameters()),
            p => p.ParameterType.Namespace!.StartsWith("Kito.Infrastructure")
              || p.ParameterType.Namespace == "Kito.Application.Abstractions");
}
