using Allure.Net.Commons;
using Reqnroll;

namespace Scheduler.Api.IntegrationTests.Gherkin;

/// <summary>Gives each scenario its epic, its rule and its Jira link in the Allure report (ADR-007).</summary>
[Binding]
public sealed class ShowInAllure(ScenarioContext scenario)
{
    private const string Epic = "epic:";

    [BeforeScenario]
    public void AddLabels()
    {
        if (scenario.RuleInfo is { } rule)
        {
            AllureApi.AddStory($"Rule: {rule.Title}");
        }

        foreach (var tag in scenario.ScenarioInfo.CombinedTags)
        {
            if (tag.StartsWith(Epic, StringComparison.Ordinal))
            {
                AllureApi.AddEpic(tag[Epic.Length..].Replace('_', ' '));
            }
            else if (tag.StartsWith("SCRUM-", StringComparison.Ordinal) && !tag.Contains("-AC", StringComparison.Ordinal))
            {
                AllureApi.AddIssue(tag);
            }
        }
    }
}
