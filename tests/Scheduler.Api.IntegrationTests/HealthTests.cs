using System.Net;
using Microsoft.AspNetCore.Mvc.Testing;

namespace Scheduler.Api.IntegrationTests;

[AllureEpic("E1: Project foundation & CI/CD")]
[AllureFeature("Health check")]
[AllureStory("Layered solution")]
[AllureIssue("SCRUM-40")]
public class HealthTests(WebApplicationFactory<Program> factory) : IClassFixture<WebApplicationFactory<Program>>
{
    [Fact]
    public async Task Live_endpoint_reports_healthy()
    {
        var response = await factory.CreateClient().GetAsync("/health/live");

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        Assert.Equal("Healthy", await response.Content.ReadAsStringAsync());
    }
}
