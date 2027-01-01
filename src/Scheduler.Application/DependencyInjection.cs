using Microsoft.Extensions.DependencyInjection;

namespace Scheduler.Application;

public static class DependencyInjection
{
    /// <summary>Registers the use cases. Called by every host (Api, Worker).</summary>
    public static IServiceCollection AddApplication(this IServiceCollection services) => services;
}
