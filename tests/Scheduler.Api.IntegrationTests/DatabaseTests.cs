using Microsoft.Data.SqlClient;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.SqlServer.Dac;
using Scheduler.Infrastructure;
using Testcontainers.MsSql;

namespace Scheduler.Api.IntegrationTests;

/// <summary>
/// Starts an empty SQL Server, publishes the .dacpac to it and uses it through EF Core.
/// Needs Docker. Kept small: the full API test setup is SCRUM-31.
/// </summary>
[AllureEpic("E1: Project foundation & CI/CD")]
[AllureFeature("Database")]
[AllureStory("Solution skeleton")]
[AllureIssue("SCRUM-11")]
public sealed class DatabaseTests : IAsyncLifetime
{
    private const string Database = "scheduler";

    private readonly MsSqlContainer _sqlServer = new MsSqlBuilder("mcr.microsoft.com/mssql/server:2022-latest").Build();

    public Task InitializeAsync() => _sqlServer.StartAsync();

    public Task DisposeAsync() => _sqlServer.DisposeAsync().AsTask();

    private string ConnectionString(string database) =>
        new SqlConnectionStringBuilder(_sqlServer.GetConnectionString()) { InitialCatalog = database }.ConnectionString;

    private void PublishDacpac() =>
        new DacServices(ConnectionString("master")).Deploy(
            DacPackage.Load(DacpacPath()), Database, upgradeExisting: true);

    private static string DacpacPath() =>
        Directory.EnumerateFiles(
                Path.Combine(AppContext.BaseDirectory, "../../../../../src/Scheduler.Database/bin"),
                "Scheduler.Database.dacpac",
                SearchOption.AllDirectories)
            .First();

    private SchedulerDbContext ContextFromConfiguration()
    {
        var configuration = new ConfigurationBuilder()
            .AddInMemoryCollection(new Dictionary<string, string?> { ["ConnectionStrings:Scheduler"] = ConnectionString(Database) })
            .Build();
        var services = new ServiceCollection().AddInfrastructure(configuration).BuildServiceProvider();
        return services.CreateScope().ServiceProvider.GetRequiredService<SchedulerDbContext>();
    }

    [Fact]
    public async Task Dacpac_publishes_to_an_empty_SQL_Server()
    {
        PublishDacpac();

        await using var connection = new SqlConnection(ConnectionString(Database));
        await connection.OpenAsync();
        await using var command = new SqlCommand("SELECT COUNT(*) FROM sys.schemas WHERE name = 'scheduling'", connection);
        ((int)(await command.ExecuteScalarAsync())!).Should().Be(1);
    }

    [Fact]
    public async Task Context_connects_to_the_published_database()
    {
        PublishDacpac();

        await using var context = ContextFromConfiguration();

        (await context.Database.CanConnectAsync()).Should().BeTrue();
    }

    [Fact]
    public async Task Context_uses_the_scheduling_schema_and_generates_no_migrations()
    {
        PublishDacpac();

        await using var context = ContextFromConfiguration();

        context.Model.GetDefaultSchema().Should().Be("scheduling");
        context.Database.GetMigrations().Should().BeEmpty();
        var schemas = await context.Database
            .SqlQueryRaw<string>("SELECT name AS [Value] FROM sys.schemas WHERE name = 'scheduling'")
            .ToListAsync();
        schemas.Should().Equal("scheduling");
    }
}
