using System.Net;
using Microsoft.AspNetCore.Mvc.Testing;
using Reqnroll;

namespace Scheduler.Api.IntegrationTests.Steps;

[Binding]
public sealed class HealthCheckSteps : IDisposable
{
    private readonly WebApplicationFactory<Program> factory = new();
    private HttpResponseMessage? response;

    [When("I ask the API if it is alive")]
    public async Task AskIfAlive() => response = await factory.CreateClient().GetAsync("/health/live");

    [Then("it answers {string}")]
    public async Task Answers(string answer)
    {
        response!.StatusCode.Should().Be(HttpStatusCode.OK);
        (await response.Content.ReadAsStringAsync()).Should().Be(answer);
    }

    public void Dispose()
    {
        response?.Dispose();
        factory.Dispose();
    }
}
