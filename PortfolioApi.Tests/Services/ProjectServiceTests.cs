using PortfolioApi.Models;
using PortfolioApi.Services;
using PortfolioApi.Tests.Infrastructure;

namespace PortfolioApi.Tests.Services;

public class ProjectServiceTests : IDisposable
{
    private readonly TestDatabase _database = new();

    public void Dispose() => _database.Dispose();

    [Fact]
    public async Task GetAllAsync_ZonderProjecten_GeeftLegeLijst()
    {
        // Arrange
        await using var context = _database.CreateContext();
        var service = new ProjectService(context);

        // Act
        var result = await service.GetAllAsync();

        // Assert
        Assert.Empty(result);
    }

    [Fact]
    public async Task GetAllAsync_MetTweeProjecten_GeeftBeideAlsDto()
    {
        // Arrange
        await using var context = _database.CreateContext();
        context.Projects.AddRange(
            new Project { Title = "Een", Description = "A", Tags = ["x"], GitHubUrl = "u1", LastUpdated = new DateTime(2026, 1, 1) },
            new Project { Title = "Twee", Description = "B", Tags = ["y", "z"], GitHubUrl = "u2", LastUpdated = new DateTime(2026, 2, 2) });
        await context.SaveChangesAsync();
        var service = new ProjectService(context);

        // Act
        var result = await service.GetAllAsync();

        // Assert
        Assert.Equal(2, result.Count);
        var twee = Assert.Single(result, p => p.Title == "Twee");
        Assert.Equal(new List<string> { "y", "z" }, twee.Tags);
        Assert.Equal(new DateTime(2026, 2, 2), twee.Date);
    }

    [Fact]
    public async Task GetByIdAsync_BestaandId_GeeftDto()
    {
        // Arrange
        await using var context = _database.CreateContext();
        var project = new Project { Title = "Zoekmij", Description = "D", Tags = ["t"], GitHubUrl = "u", LastUpdated = new DateTime(2026, 3, 3) };
        context.Projects.Add(project);
        await context.SaveChangesAsync();
        var service = new ProjectService(context);

        // Act
        var result = await service.GetByIdAsync(project.Id);

        // Assert
        Assert.NotNull(result);
        Assert.Equal(project.Id, result.Id);
        Assert.Equal("Zoekmij", result.Title);
        Assert.Equal(new DateTime(2026, 3, 3), result.Date);
    }

    [Fact]
    public async Task GetByIdAsync_OnbekendId_GeeftNull()
    {
        // Arrange
        await using var context = _database.CreateContext();
        var service = new ProjectService(context);

        // Act
        var result = await service.GetByIdAsync(9999);

        // Assert
        Assert.Null(result);
    }

    [Fact]
    public async Task CreateAsync_GeldigeDto_SlaatOpEnGeeftDtoMetGegenereerdeIdTerug()
    {
        // Arrange
        await using var context = _database.CreateContext();
        var service = new ProjectService(context);
        var dto = TestData.NewProject();

        // Act
        var result = await service.CreateAsync(dto);

        // Assert
        Assert.True(result.Id > 0);
        Assert.Equal(dto.Title, result.Title);

        await using var verseContext = _database.CreateContext();   // echt opgeslagen, niet alleen in de tracker
        var opgeslagen = await verseContext.Projects.FindAsync(result.Id);
        Assert.NotNull(opgeslagen);
        Assert.Equal(dto.Description, opgeslagen.Description);
        Assert.Equal(dto.Tags, opgeslagen.Tags);
        Assert.Equal(dto.GitHubUrl, opgeslagen.GitHubUrl);
        Assert.Equal(dto.Date, opgeslagen.LastUpdated);
    }

    [Fact]
    public async Task UpdateAsync_BestaandId_WijzigtAlleVelden()
    {
        // Arrange
        await using var context = _database.CreateContext();
        var service = new ProjectService(context);
        var aangemaakt = await service.CreateAsync(TestData.NewProject());
        var wijziging = TestData.UpdatedProject();

        // Act
        var result = await service.UpdateAsync(aangemaakt.Id, wijziging);

        // Assert
        Assert.True(result);
        await using var verseContext = _database.CreateContext();
        var opgeslagen = await verseContext.Projects.FindAsync(aangemaakt.Id);
        Assert.NotNull(opgeslagen);
        Assert.Equal(wijziging.Title, opgeslagen.Title);
        Assert.Equal(wijziging.Description, opgeslagen.Description);
        Assert.Equal(wijziging.Tags, opgeslagen.Tags);
        Assert.Equal(wijziging.GitHubUrl, opgeslagen.GitHubUrl);
        Assert.Equal(wijziging.Date, opgeslagen.LastUpdated);
    }

    [Fact]
    public async Task UpdateAsync_OnbekendId_GeeftFalse()
    {
        // Arrange
        await using var context = _database.CreateContext();
        var service = new ProjectService(context);

        // Act
        var result = await service.UpdateAsync(9999, TestData.UpdatedProject());

        // Assert
        Assert.False(result);
    }

    [Fact]
    public async Task DeleteAsync_BestaandId_VerwijdertHetProject()
    {
        // Arrange
        await using var context = _database.CreateContext();
        var service = new ProjectService(context);
        var aangemaakt = await service.CreateAsync(TestData.NewProject());

        // Act
        var result = await service.DeleteAsync(aangemaakt.Id);

        // Assert
        Assert.True(result);
        await using var verseContext = _database.CreateContext();
        Assert.Null(await verseContext.Projects.FindAsync(aangemaakt.Id));
    }

    [Fact]
    public async Task DeleteAsync_OnbekendId_GeeftFalse()
    {
        // Arrange
        await using var context = _database.CreateContext();
        var service = new ProjectService(context);

        // Act
        var result = await service.DeleteAsync(9999);

        // Assert
        Assert.False(result);
    }
}
