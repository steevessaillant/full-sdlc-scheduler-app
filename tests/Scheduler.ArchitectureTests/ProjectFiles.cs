using System.Xml.Linq;

namespace Scheduler.ArchitectureTests;

/// <summary>Reads the project files of this repository.</summary>
internal static class ProjectFiles
{
    public static readonly string Root = FindRepositoryRoot();

    /// <param name="folder">"src" or "tests".</param>
    /// <param name="itemType">"ProjectReference" or "PackageReference".</param>
    /// <returns>The names of the referenced projects or packages.</returns>
    public static IEnumerable<string> References(string folder, string project, string itemType) =>
        ReadItems(Path.Combine(folder, project, $"{project}.csproj"), itemType);

    /// <returns>The names of the packages that every test project gets.</returns>
    public static IEnumerable<string> SharedTestPackages() =>
        ReadItems(Path.Combine("tests", "Directory.Build.props"), "PackageReference");

    private static IEnumerable<string> ReadItems(string file, string itemType) =>
        XDocument.Load(Path.Combine(Root, file))
            .Descendants(itemType)
            .Select(reference => reference.Attribute("Include")!.Value)
            .Select(name => itemType == "ProjectReference"
                ? Path.GetFileNameWithoutExtension(name.Replace('\\', '/'))
                : name);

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
