using Microsoft.Extensions.DependencyInjection;

namespace Scheduler.Infrastructure;

public static class DependencyInjection
{
    /// <summary>Registers the adapters behind the Application interfaces (database, email).</summary>
    public static IServiceCollection AddInfrastructure(this IServiceCollection services) => services;
}
