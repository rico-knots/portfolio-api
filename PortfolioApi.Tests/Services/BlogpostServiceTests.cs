using PortfolioApi.Models;
using PortfolioApi.Services;
using PortfolioApi.Tests.Infrastructure;

namespace PortfolioApi.Tests.Services;

public class BlogpostServiceTests : IDisposable
{
    private readonly TestDatabase _database = new();

    public void Dispose() => _database.Dispose();

    [Fact]
    public async Task GetAllAsync_ZonderBlogposts_GeeftLegeLijst()
    {
        // Arrange
        await using var context = _database.CreateContext();
        var service = new BlogpostService(context);

        // Act
        var result = await service.GetAllAsync();

        // Assert
        Assert.Empty(result);
    }

    [Fact]
    public async Task GetAllAsync_MetTweeBlogposts_GeeftBeideAlsDto()
    {
        // Arrange
        await using var context = _database.CreateContext();
        context.Blogposts.AddRange(
            new Blogpost { Title = "Een", Content = "A", PublishedAt = new DateTime(2026, 1, 1) },
            new Blogpost { Title = "Twee", Content = "B", PublishedAt = new DateTime(2026, 2, 2) });
        await context.SaveChangesAsync();
        var service = new BlogpostService(context);

        // Act
        var result = await service.GetAllAsync();

        // Assert
        Assert.Equal(2, result.Count);
        var twee = Assert.Single(result, b => b.Title == "Twee");
        Assert.Equal("B", twee.Content);
        Assert.Equal(new DateTime(2026, 2, 2), twee.PublishedAt);
    }

    [Fact]
    public async Task GetByIdAsync_BestaandId_GeeftDto()
    {
        // Arrange
        await using var context = _database.CreateContext();
        var post = new Blogpost { Title = "Zoekmij", Content = "C", PublishedAt = new DateTime(2026, 3, 3) };
        context.Blogposts.Add(post);
        await context.SaveChangesAsync();
        var service = new BlogpostService(context);

        // Act
        var result = await service.GetByIdAsync(post.Id);

        // Assert
        Assert.NotNull(result);
        Assert.Equal(post.Id, result.Id);
        Assert.Equal("Zoekmij", result.Title);
    }

    [Fact]
    public async Task GetByIdAsync_OnbekendId_GeeftNull()
    {
        // Arrange
        await using var context = _database.CreateContext();
        var service = new BlogpostService(context);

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
        var service = new BlogpostService(context);
        var dto = TestData.NewBlogpost();

        // Act
        var result = await service.CreateAsync(dto);

        // Assert
        Assert.True(result.Id > 0);
        await using var verseContext = _database.CreateContext();
        var opgeslagen = await verseContext.Blogposts.FindAsync(result.Id);
        Assert.NotNull(opgeslagen);
        Assert.Equal(dto.Title, opgeslagen.Title);
        Assert.Equal(dto.Content, opgeslagen.Content);
        Assert.Equal(dto.PublishedAt, opgeslagen.PublishedAt);
    }

    [Fact]
    public async Task UpdateAsync_BestaandId_WijzigtAlleVeldenInclusiefPublicatiedatum()
    {
        // Arrange
        await using var context = _database.CreateContext();
        var service = new BlogpostService(context);
        var aangemaakt = await service.CreateAsync(TestData.NewBlogpost());
        var wijziging = TestData.UpdatedBlogpost();

        // Act
        var result = await service.UpdateAsync(aangemaakt.Id, wijziging);

        // Assert
        Assert.True(result);
        await using var verseContext = _database.CreateContext();
        var opgeslagen = await verseContext.Blogposts.FindAsync(aangemaakt.Id);
        Assert.NotNull(opgeslagen);
        Assert.Equal(wijziging.Title, opgeslagen.Title);
        Assert.Equal(wijziging.Content, opgeslagen.Content);
        Assert.Equal(wijziging.PublishedAt, opgeslagen.PublishedAt);
    }

    [Fact]
    public async Task UpdateAsync_OnbekendId_GeeftFalse()
    {
        // Arrange
        await using var context = _database.CreateContext();
        var service = new BlogpostService(context);

        // Act
        var result = await service.UpdateAsync(9999, TestData.UpdatedBlogpost());

        // Assert
        Assert.False(result);
    }

    [Fact]
    public async Task DeleteAsync_BestaandId_VerwijdertDeBlogpost()
    {
        // Arrange
        await using var context = _database.CreateContext();
        var service = new BlogpostService(context);
        var aangemaakt = await service.CreateAsync(TestData.NewBlogpost());

        // Act
        var result = await service.DeleteAsync(aangemaakt.Id);

        // Assert
        Assert.True(result);
        await using var verseContext = _database.CreateContext();
        Assert.Null(await verseContext.Blogposts.FindAsync(aangemaakt.Id));
    }

    [Fact]
    public async Task DeleteAsync_OnbekendId_GeeftFalse()
    {
        // Arrange
        await using var context = _database.CreateContext();
        var service = new BlogpostService(context);

        // Act
        var result = await service.DeleteAsync(9999);

        // Assert
        Assert.False(result);
    }
}
