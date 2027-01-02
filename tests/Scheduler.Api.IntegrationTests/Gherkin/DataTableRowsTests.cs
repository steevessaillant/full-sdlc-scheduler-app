using System.Text.Json;
using Reqnroll;

namespace Scheduler.Api.IntegrationTests.Gherkin;

[AllureEpic("E8: Functional coverage")]
[AllureFeature("Gherkin")]
[AllureStory("Data tables")]
[AllureIssue("SCRUM-147")]
public class DataTableRowsTests
{
    private sealed record Booking(string Title, TimeOnly StartTime, int Seats);

    private static DataTable Table(string column, string time, string seats)
    {
        var table = new DataTable("Title", column, "Seats");
        table.AddRow("Review", time, seats);
        return table;
    }

    [Fact]
    public void Reads_text_times_and_numbers() =>
        Table("Start time", "13:30", "4").ToRows<Booking>().Should().Equal(new Booking("Review", new TimeOnly(13, 30), 4));

    [Theory]
    [InlineData("Strat time", "13:30", "4")]
    [InlineData("Start time", "25:00", "4")]
    [InlineData("Start time", "13:30", "four")]
    public void Refuses_a_misspelled_column_or_a_wrong_value(string column, string time, string seats) =>
        Table(column, time, seats).Invoking(table => table.ToRows<Booking>()).Should().Throw<JsonException>();
}
