using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;

namespace Scheduler.Infrastructure;

public static class DependencyInjection
{
    /// <summary>
    /// Registers the adapters behind the Application interfaces (database, email).
    /// The SQL Server connection string is <c>ConnectionStrings:Scheduler</c>.
    /// </summary>
    public static IServiceCollection AddInfrastructure(this IServiceCollection services, IConfiguration configuration) =>
        services.AddDbContext<SchedulerDbContext>(options =>
            options.UseSqlServer(configuration.GetConnectionString("Scheduler")));
}
