using System.Net;
using System.Net.Http.Json;
using PortfolioApi.Dtos.Blogpost;
using PortfolioApi.Security;
using PortfolioApi.Tests.Infrastructure;

namespace PortfolioApi.Tests.Endpoints;

public class BlogpostEndpointsTests(PortfolioApiFactory factory) : IClassFixture<PortfolioApiFactory>
{
    // ---------- Lezen: iedereen ----------

    [Fact]
    public async Task GetAll_Anoniem_Geeft200()
    {
        // Arrange
        var client = factory.CreateAnonymousClient();

        // Act
        var response = await client.GetAsync("/api/blogposts");

        // Assert
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        var blogposts = await response.Content.ReadFromJsonAsync<List<BlogpostDto>>();
        Assert.NotNull(blogposts);
    }

    [Fact]
    public async Task GetAll_NaAanmaken_BevatDeNieuweBlogpost()
    {
        // Arrange
        var editor = await factory.CreateLoggedInClientAsync(Roles.Editor);
        var aangemaakt = await MaakBlogpostAanAsync(editor, TestData.NewBlogpost("Staat in de lijst"));
        var anoniem = factory.CreateAnonymousClient();

        // Act
        var blogposts = await anoniem.GetFromJsonAsync<List<BlogpostDto>>("/api/blogposts");

        // Assert
        Assert.NotNull(blogposts);
        Assert.Contains(blogposts, b => b.Id == aangemaakt.Id && b.Title == "Staat in de lijst");
    }

    [Fact]
    public async Task GetById_Anoniem_BestaandId_Geeft200MetDeBlogpost()
    {
        // Arrange
        var editor = await factory.CreateLoggedInClientAsync(Roles.Editor);
        var aangemaakt = await MaakBlogpostAanAsync(editor, TestData.NewBlogpost());
        var anoniem = factory.CreateAnonymousClient();

        // Act
        var response = await anoniem.GetAsync($"/api/blogposts/{aangemaakt.Id}");

        // Assert
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        var blogpost = await response.Content.ReadFromJsonAsync<BlogpostDto>();
        Assert.Equal(aangemaakt, blogpost);
    }

    [Fact]
    public async Task GetById_OnbekendId_Geeft404()
    {
        // Arrange
        var client = factory.CreateAnonymousClient();

        // Act
        var response = await client.GetAsync("/api/blogposts/999999");

        // Assert
        Assert.Equal(HttpStatusCode.NotFound, response.StatusCode);
    }

    // ---------- POST ----------

    [Fact]
    public async Task Post_Anoniem_Geeft401()
    {
        // Arrange
        var client = factory.CreateAnonymousClient();

        // Act
        var response = await client.PostAsJsonAsync("/api/blogposts", TestData.NewBlogpost());

        // Assert
        Assert.Equal(HttpStatusCode.Unauthorized, response.StatusCode);
    }

    [Fact]
    public async Task Post_AlsGast_Geeft403()
    {
        // Arrange
        var gast = await factory.CreateLoggedInClientAsync(Roles.Gast);

        // Act
        var response = await gast.PostAsJsonAsync("/api/blogposts", TestData.NewBlogpost());

        // Assert
        Assert.Equal(HttpStatusCode.Forbidden, response.StatusCode);
    }

    [Theory]
    [InlineData(Roles.Editor)]
    [InlineData(Roles.Admin)]
    public async Task Post_MetSchrijfrol_Geeft201EnItemIsOpvraagbaar(string rol)
    {
        // Arrange
        var client = await factory.CreateLoggedInClientAsync(rol);
        var dto = TestData.NewBlogpost("Aangemaakt door " + rol);

        // Act
        var response = await client.PostAsJsonAsync("/api/blogposts", dto);

        // Assert
        Assert.Equal(HttpStatusCode.Created, response.StatusCode);
        var aangemaakt = await response.Content.ReadFromJsonAsync<BlogpostDto>();
        Assert.NotNull(aangemaakt);
        Assert.True(aangemaakt.Id > 0);                                       // Id wordt door de database gekozen
        Assert.Equal($"/api/blogposts/{aangemaakt.Id}", response.Headers.Location?.ToString());

        var opgehaald = await client.GetFromJsonAsync<BlogpostDto>($"/api/blogposts/{aangemaakt.Id}");
        Assert.Equal(aangemaakt, opgehaald);
        Assert.Equal(dto.Content, opgehaald!.Content);
    }

    // ---------- PUT ----------

    [Fact]
    public async Task Put_Anoniem_Geeft401()
    {
        // Arrange
        var client = factory.CreateAnonymousClient();

        // Act
        var response = await client.PutAsJsonAsync("/api/blogposts/1", TestData.UpdatedBlogpost());

        // Assert
        Assert.Equal(HttpStatusCode.Unauthorized, response.StatusCode);
    }

    [Fact]
    public async Task Put_AlsGast_Geeft403()
    {
        // Arrange
        var gast = await factory.CreateLoggedInClientAsync(Roles.Gast);

        // Act
        var response = await gast.PutAsJsonAsync("/api/blogposts/1", TestData.UpdatedBlogpost());

        // Assert
        Assert.Equal(HttpStatusCode.Forbidden, response.StatusCode);
    }

    [Theory]
    [InlineData(Roles.Editor)]
    [InlineData(Roles.Admin)]
    public async Task Put_MetSchrijfrol_Geeft204EnWijzigingIsZichtbaar(string rol)
    {
        // Arrange
        var client = await factory.CreateLoggedInClientAsync(rol);
        var aangemaakt = await MaakBlogpostAanAsync(client, TestData.NewBlogpost());
        var wijziging = TestData.UpdatedBlogpost("Gewijzigd door " + rol);

        // Act
        var response = await client.PutAsJsonAsync($"/api/blogposts/{aangemaakt.Id}", wijziging);

        // Assert
        Assert.Equal(HttpStatusCode.NoContent, response.StatusCode);
        var opgehaald = await client.GetFromJsonAsync<BlogpostDto>($"/api/blogposts/{aangemaakt.Id}");
        Assert.NotNull(opgehaald);
        Assert.Equal(aangemaakt.Id, opgehaald.Id);
        Assert.Equal(wijziging.Title, opgehaald.Title);
        Assert.Equal(wijziging.Content, opgehaald.Content);
        Assert.Equal(wijziging.PublishedAt, opgehaald.PublishedAt);
    }

    [Fact]
    public async Task Put_OnbekendId_AlsEditor_Geeft404()
    {
        // Arrange
        var editor = await factory.CreateLoggedInClientAsync(Roles.Editor);

        // Act
        var response = await editor.PutAsJsonAsync("/api/blogposts/999999", TestData.UpdatedBlogpost());

        // Assert
        Assert.Equal(HttpStatusCode.NotFound, response.StatusCode);
    }

    // ---------- DELETE ----------

    [Fact]
    public async Task Delete_Anoniem_Geeft401()
    {
        // Arrange
        var client = factory.CreateAnonymousClient();

        // Act
        var response = await client.DeleteAsync("/api/blogposts/1");

        // Assert
        Assert.Equal(HttpStatusCode.Unauthorized, response.StatusCode);
    }

    [Fact]
    public async Task Delete_AlsGast_Geeft403()
    {
        // Arrange
        var gast = await factory.CreateLoggedInClientAsync(Roles.Gast);

        // Act
        var response = await gast.DeleteAsync("/api/blogposts/1");

        // Assert
        Assert.Equal(HttpStatusCode.Forbidden, response.StatusCode);
    }

    [Theory]
    [InlineData(Roles.Editor)]
    [InlineData(Roles.Admin)]
    public async Task Delete_MetSchrijfrol_Geeft204EnDaarnaGetGeeft404(string rol)
    {
        // Arrange
        var client = await factory.CreateLoggedInClientAsync(rol);
        var aangemaakt = await MaakBlogpostAanAsync(client, TestData.NewBlogpost());

        // Act
        var response = await client.DeleteAsync($"/api/blogposts/{aangemaakt.Id}");

        // Assert
        Assert.Equal(HttpStatusCode.NoContent, response.StatusCode);
        var daarna = await client.GetAsync($"/api/blogposts/{aangemaakt.Id}");
        Assert.Equal(HttpStatusCode.NotFound, daarna.StatusCode);
    }

    [Fact]
    public async Task Delete_OnbekendId_AlsEditor_Geeft404()
    {
        // Arrange
        var editor = await factory.CreateLoggedInClientAsync(Roles.Editor);

        // Act
        var response = await editor.DeleteAsync("/api/blogposts/999999");

        // Assert
        Assert.Equal(HttpStatusCode.NotFound, response.StatusCode);
    }

    // ---------- Hulpmethode ----------

    private static async Task<BlogpostDto> MaakBlogpostAanAsync(HttpClient client, CreateBlogpostDto dto)
    {
        var response = await client.PostAsJsonAsync("/api/blogposts", dto);
        response.EnsureSuccessStatusCode();
        return (await response.Content.ReadFromJsonAsync<BlogpostDto>())!;
    }
}
