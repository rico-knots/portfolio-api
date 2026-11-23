using Microsoft.Data.Sqlite;
using Microsoft.EntityFrameworkCore;
using PortfolioApi.Data;

namespace PortfolioApi.Tests.Infrastructure;

/// <summary>
/// Een verse, lege SQLite in-memory database per test. Alleen voor tests:
/// de applicatie zelf gebruikt SQL Server. De verbinding blijft open, anders verdwijnt de database.
/// </summary>
public sealed class TestDatabase : IDisposable
{
    private readonly SqliteConnection _connection = new("DataSource=:memory:");

    public TestDatabase()
    {
        _connection.Open();
        using var context = CreateContext();
        context.Database.EnsureCreated();
    }

    /// <summary>Nieuwe DbContext op dezelfde database. Handig om te controleren of iets echt is opgeslagen.</summary>
    public AppDbContext CreateContext()
    {
        var options = new DbContextOptionsBuilder<AppDbContext>()
            .UseSqlite(_connection)
            .Options;
        return new AppDbContext(options);
    }

    public void Dispose() => _connection.Dispose();
}
