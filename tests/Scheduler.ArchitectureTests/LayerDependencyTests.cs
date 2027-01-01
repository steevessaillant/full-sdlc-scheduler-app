namespace Scheduler.ArchitectureTests;

/// <summary>
/// Guards ADR-001. Reads the project files, so a forbidden reference fails
/// even before any code uses it.
/// </summary>
[AllureEpic("E1: Project foundation & CI/CD")]
[AllureFeature("Architecture rules")]
[AllureStory("Layered solution")]
[AllureIssue("SCRUM-40")]
public class LayerDependencyTests
{
    private static readonly Dictionary<string, string[]> AllowedReferences = new()
    {
        ["Scheduler.Domain"] = [],
        ["Scheduler.Contracts"] = [],
        ["Scheduler.Application"] = ["Scheduler.Domain"],
        ["Scheduler.Infrastructure"] = ["Scheduler.Application"],
        ["Scheduler.Api"] = ["Scheduler.Application", "Scheduler.Contracts", "Scheduler.Infrastructure"],
        ["Scheduler.Worker"] = ["Scheduler.Application", "Scheduler.Infrastructure"],
    };

    public static TheoryData<string> Projects => new(AllowedReferences.Keys);

    [Theory]
    [MemberData(nameof(Projects))]
    public void Project_references_only_the_layers_it_is_allowed_to(string project) =>
        ProjectFiles.References("src", project, "ProjectReference")
            .Should().BeSubsetOf(AllowedReferences[project]);

    [Theory]
    [InlineData("Scheduler.Domain")]
    [InlineData("Scheduler.Contracts")]
    public void Project_uses_no_packages(string project) =>
        ProjectFiles.References("src", project, "PackageReference").Should().BeEmpty();

    [Fact]
    public void Every_source_project_has_a_dependency_rule()
    {
        var projects = Directory
            .EnumerateFiles(Path.Combine(ProjectFiles.Root, "src"), "*.csproj", new EnumerationOptions
            {
                RecurseSubdirectories = true,
                MaxRecursionDepth = 1,
            })
            .Select(path => Path.GetFileNameWithoutExtension(path)!);

        projects.Should().BeEquivalentTo(AllowedReferences.Keys);
    }
}
