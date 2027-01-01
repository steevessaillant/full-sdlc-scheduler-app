using Microsoft.EntityFrameworkCore;

namespace Scheduler.Infrastructure;

/// <summary>
/// Maps to the schema that <c>Scheduler.Database</c> owns. It has no entities yet and generates
/// no migrations: the tables come with their stories.
/// </summary>
public class SchedulerDbContext(DbContextOptions<SchedulerDbContext> options) : DbContext(options)
{
    public const string Schema = "scheduling";

    protected override void OnModelCreating(ModelBuilder modelBuilder) => modelBuilder.HasDefaultSchema(Schema);
}
