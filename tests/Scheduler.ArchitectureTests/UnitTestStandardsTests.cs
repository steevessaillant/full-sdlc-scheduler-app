namespace Scheduler.ArchitectureTests;

/// <summary>
/// Keeps the unit tests away from databases, networks and web servers: their projects
/// cannot reference anything that reaches one. See docs/unit-test-standards.md.
/// </summary>
[AllureEpic("E6: Quality & test pyramid")]
[AllureFeature("Unit test standards")]
[AllureStory("Unit test standards and coverage gate")]
[AllureIssue("SCRUM-30")]
public class UnitTestStandardsTests
{
    [Theory]
    [InlineData("Scheduler.Domain.UnitTests", "Scheduler.Domain")]
    [InlineData("Scheduler.Application.UnitTests", "Scheduler.Application")]
    public void Unit_tests_reference_only_the_layer_they_test(string project, string layer) =>
        ProjectFiles.References("tests", project, "ProjectReference").Should().Equal(layer);

    [Theory]
    [InlineData("Scheduler.Domain.UnitTests")]
    [InlineData("Scheduler.Application.UnitTests")]
    public void Unit_tests_add_no_package_except_the_one_for_fakes(string project) =>
        ProjectFiles.References("tests", project, "PackageReference").Should().BeSubsetOf(["NSubstitute"]);

    [Fact]
    public void Every_test_project_shares_only_test_tools() =>
        ProjectFiles.SharedTestPackages().Should().BeSubsetOf(
        [
            "Microsoft.NET.Test.Sdk",
            "xunit",
            "xunit.runner.visualstudio",
            "coverlet.collector",
            "Allure.Xunit",
            "AwesomeAssertions",
        ]);
}
