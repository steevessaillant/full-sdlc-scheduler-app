using System.Xml.Linq;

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
    private static readonly string SourceDirectory = Path.Combine(FindRepositoryRoot(), "src");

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
    public void Project_references_only_the_layers_it_is_allowed_to(string project)
    {
        var forbidden = References(project, "ProjectReference")
            .Select(path => Path.GetFileNameWithoutExtension(path.Replace('\\', '/')))
            .Except(AllowedReferences[project]);

        Assert.Empty(forbidden);
    }

    [Theory]
    [InlineData("Scheduler.Domain")]
    [InlineData("Scheduler.Contracts")]
    public void Project_uses_no_packages(string project) =>
        Assert.Empty(References(project, "PackageReference"));

    [Fact]
    public void Every_source_project_has_a_dependency_rule()
    {
        var projects = Directory
            .EnumerateFiles(SourceDirectory, "*.csproj", new EnumerationOptions
            {
                RecurseSubdirectories = true,
                MaxRecursionDepth = 1,
            })
            .Select(path => Path.GetFileNameWithoutExtension(path)!);

        Assert.Equal(AllowedReferences.Keys.Order(), projects.Order());
    }

    private static IEnumerable<string> References(string project, string itemType) =>
        XDocument.Load(Path.Combine(SourceDirectory, project, $"{project}.csproj"))
            .Descendants(itemType)
            .Select(reference => reference.Attribute("Include")!.Value);

    private static string FindRepositoryRoot()
    {
        var directory = new DirectoryInfo(AppContext.BaseDirectory);
        while (directory is not null && !File.Exists(Path.Combine(directory.FullName, "Scheduler.sln")))
        {
            directory = directory.Parent;
        }

        return directory?.FullName
            ?? throw new InvalidOperationException("Scheduler.sln was not found above the test output folder.");
    }
}
