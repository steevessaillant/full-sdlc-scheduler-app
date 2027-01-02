using System.Text.Json;
using System.Text.Json.Serialization;
using Reqnroll;

namespace Scheduler.Api.IntegrationTests.Gherkin;

/// <summary>
/// Reads a Gherkin data table. Use it instead of Reqnroll's CreateSet, which silently ignores a misspelled
/// column and reads a type that it does not know, such as TimeOnly, as its default value.
/// </summary>
public static class DataTableRows
{
    private static readonly JsonSerializerOptions Strict = new(JsonSerializerDefaults.Web)
    {
        UnmappedMemberHandling = JsonUnmappedMemberHandling.Disallow,
        RespectRequiredConstructorParameters = true,
        Converters = { new JsonStringEnumConverter() },
    };

    /// <summary>One T per row. The column "Start time" fills StartTime. Any mistake in the table is an error.</summary>
    public static IReadOnlyList<T> ToRows<T>(this DataTable table) =>
        [.. table.Rows.Select(row => JsonSerializer.Deserialize<T>(
            JsonSerializer.Serialize(row.ToDictionary(cell => cell.Key.Replace(" ", ""), cell => cell.Value)), Strict)!)];
}
