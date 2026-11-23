using System.Net;
using System.Net.Http.Json;
using PortfolioApi.Dtos.Project;
using PortfolioApi.Security;
using PortfolioApi.Tests.Infrastructure;

namespace PortfolioApi.Tests.Endpoints;

public class ProjectEndpointsTests(PortfolioApiFactory factory) : IClassFixture<PortfolioApiFactory>
{
    // ---------- Lezen: iedereen ----------

    [Fact]
    public async Task GetAll_Anoniem_Geeft200()
    {
        // Arrange
        var client = factory.CreateAnonymousClient();

        // Act
        var response = await client.GetAsync("/api/projects");

        // Assert
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        var projecten = await response.Content.ReadFromJsonAsync<List<ProjectDto>>();
        Assert.NotNull(projecten);
    }

    [Fact]
    public async Task GetAll_NaAanmaken_BevatHetNieuweProject()
    {
        // Arrange
        var editor = await factory.CreateLoggedInClientAsync(Roles.Editor);
        var aangemaakt = await MaakProjectAanAsync(editor, TestData.NewProject("Staat in de lijst"));
        var anoniem = factory.CreateAnonymousClient();

        // Act
        var projecten = await anoniem.GetFromJsonAsync<List<ProjectDto>>("/api/projects");

        // Assert
        Assert.NotNull(projecten);
        Assert.Contains(projecten, p => p.Id == aangemaakt.Id && p.Title == "Staat in de lijst");
    }

    [Fact]
    public async Task GetById_Anoniem_BestaandId_Geeft200MetHetProject()
    {
        // Arrange
        var editor = await factory.CreateLoggedInClientAsync(Roles.Editor);
        var aangemaakt = await MaakProjectAanAsync(editor, TestData.NewProject());
        var anoniem = factory.CreateAnonymousClient();

        // Act
        var response = await anoniem.GetAsync($"/api/projects/{aangemaakt.Id}");

        // Assert
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        var project = await response.Content.ReadFromJsonAsync<ProjectDto>();
        AssertZelfdeProject(aangemaakt, project);
    }

    [Fact]
    public async Task GetById_OnbekendId_Geeft404()
    {
        // Arrange
        var client = factory.CreateAnonymousClient();

        // Act
        var response = await client.GetAsync("/api/projects/999999");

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
        var response = await client.PostAsJsonAsync("/api/projects", TestData.NewProject());

        // Assert
        Assert.Equal(HttpStatusCode.Unauthorized, response.StatusCode);
    }

    [Fact]
    public async Task Post_AlsGast_Geeft403()
    {
        // Arrange
        var gast = await factory.CreateLoggedInClientAsync(Roles.Gast);

        // Act
        var response = await gast.PostAsJsonAsync("/api/projects", TestData.NewProject());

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
        var dto = TestData.NewProject("Aangemaakt door " + rol);

        // Act
        var response = await client.PostAsJsonAsync("/api/projects", dto);

        // Assert
        Assert.Equal(HttpStatusCode.Created, response.StatusCode);
        var aangemaakt = await response.Content.ReadFromJsonAsync<ProjectDto>();
        Assert.NotNull(aangemaakt);
        Assert.True(aangemaakt.Id > 0);                                       // Id wordt door de database gekozen
        Assert.Equal($"/api/projects/{aangemaakt.Id}", response.Headers.Location?.ToString());

        var opgehaald = await client.GetFromJsonAsync<ProjectDto>($"/api/projects/{aangemaakt.Id}");
        AssertZelfdeProject(aangemaakt, opgehaald);
        Assert.Equal(dto.Tags, opgehaald!.Tags);
    }

    // ---------- PUT ----------

    [Fact]
    public async Task Put_Anoniem_Geeft401()
    {
        // Arrange
        var client = factory.CreateAnonymousClient();

        // Act
        var response = await client.PutAsJsonAsync("/api/projects/1", TestData.UpdatedProject());

        // Assert
        Assert.Equal(HttpStatusCode.Unauthorized, response.StatusCode);
    }

    [Fact]
    public async Task Put_AlsGast_Geeft403()
    {
        // Arrange
        var gast = await factory.CreateLoggedInClientAsync(Roles.Gast);

        // Act
        var response = await gast.PutAsJsonAsync("/api/projects/1", TestData.UpdatedProject());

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
        var aangemaakt = await MaakProjectAanAsync(client, TestData.NewProject());
        var wijziging = TestData.UpdatedProject("Gewijzigd door " + rol);

        // Act
        var response = await client.PutAsJsonAsync($"/api/projects/{aangemaakt.Id}", wijziging);

        // Assert
        Assert.Equal(HttpStatusCode.NoContent, response.StatusCode);
        var opgehaald = await client.GetFromJsonAsync<ProjectDto>($"/api/projects/{aangemaakt.Id}");
        Assert.NotNull(opgehaald);
        Assert.Equal(aangemaakt.Id, opgehaald.Id);
        Assert.Equal(wijziging.Title, opgehaald.Title);
        Assert.Equal(wijziging.Description, opgehaald.Description);
        Assert.Equal(wijziging.Tags, opgehaald.Tags);
        Assert.Equal(wijziging.GitHubUrl, opgehaald.GitHubUrl);
        Assert.Equal(wijziging.Date, opgehaald.Date);
    }

    [Fact]
    public async Task Put_OnbekendId_AlsEditor_Geeft404()
    {
        // Arrange
        var editor = await factory.CreateLoggedInClientAsync(Roles.Editor);

        // Act
        var response = await editor.PutAsJsonAsync("/api/projects/999999", TestData.UpdatedProject());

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
        var response = await client.DeleteAsync("/api/projects/1");

        // Assert
        Assert.Equal(HttpStatusCode.Unauthorized, response.StatusCode);
    }

    [Fact]
    public async Task Delete_AlsGast_Geeft403()
    {
        // Arrange
        var gast = await factory.CreateLoggedInClientAsync(Roles.Gast);

        // Act
        var response = await gast.DeleteAsync("/api/projects/1");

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
        var aangemaakt = await MaakProjectAanAsync(client, TestData.NewProject());

        // Act
        var response = await client.DeleteAsync($"/api/projects/{aangemaakt.Id}");

        // Assert
        Assert.Equal(HttpStatusCode.NoContent, response.StatusCode);
        var daarna = await client.GetAsync($"/api/projects/{aangemaakt.Id}");
        Assert.Equal(HttpStatusCode.NotFound, daarna.StatusCode);
    }

    [Fact]
    public async Task Delete_OnbekendId_AlsEditor_Geeft404()
    {
        // Arrange
        var editor = await factory.CreateLoggedInClientAsync(Roles.Editor);

        // Act
        var response = await editor.DeleteAsync("/api/projects/999999");

        // Assert
        Assert.Equal(HttpStatusCode.NotFound, response.StatusCode);
    }

    // ---------- Hulpmethoden ----------

    // Records vergelijken een List<string> op referentie, dus we vergelijken de velden zelf.
    private static void AssertZelfdeProject(ProjectDto verwacht, ProjectDto? werkelijk)
    {
        Assert.NotNull(werkelijk);
        Assert.Equal(verwacht.Id, werkelijk.Id);
        Assert.Equal(verwacht.Title, werkelijk.Title);
        Assert.Equal(verwacht.Description, werkelijk.Description);
        Assert.Equal(verwacht.Tags, werkelijk.Tags);
        Assert.Equal(verwacht.GitHubUrl, werkelijk.GitHubUrl);
        Assert.Equal(verwacht.Date, werkelijk.Date);
    }

    private static async Task<ProjectDto> MaakProjectAanAsync(HttpClient client, CreateProjectDto dto)
    {
        var response = await client.PostAsJsonAsync("/api/projects", dto);
        response.EnsureSuccessStatusCode();
        return (await response.Content.ReadFromJsonAsync<ProjectDto>())!;
    }
}
