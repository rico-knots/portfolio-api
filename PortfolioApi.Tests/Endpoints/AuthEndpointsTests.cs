using System.Net;
using System.Net.Http.Json;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using PortfolioApi.Data;
using PortfolioApi.Dtos.Auth;
using PortfolioApi.Security;
using PortfolioApi.Tests.Infrastructure;

namespace PortfolioApi.Tests.Endpoints;

public class AuthEndpointsTests(PortfolioApiFactory factory) : IClassFixture<PortfolioApiFactory>
{
    private static string NieuwEmail() => $"{Guid.NewGuid():N}@test.nl";

    // ---------- Registratie ----------

    [Fact]
    public async Task Register_GeldigeGegevens_Geeft200EnGebruikerKrijgtRolGast()
    {
        // Arrange
        var client = factory.CreateAnonymousClient();
        var email = NieuwEmail();

        // Act
        var response = await client.PostAsJsonAsync("/api/auth/register", new RegisterDto(email, PortfolioApiFactory.TestPassword));

        // Assert
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        var user = await response.Content.ReadFromJsonAsync<UserInfoDto>();
        Assert.NotNull(user);
        Assert.Equal(email, user.Email);
        Assert.Equal(new List<string> { Roles.Gast }, user.Roles);

        // En de rol staat echt in de database, niet alleen in het antwoord.
        using var scope = factory.Services.CreateScope();
        var userManager = scope.ServiceProvider.GetRequiredService<UserManager<IdentityUser>>();
        var opgeslagen = await userManager.FindByEmailAsync(email);
        Assert.NotNull(opgeslagen);
        Assert.True(await userManager.IsInRoleAsync(opgeslagen, Roles.Gast));
    }

    [Fact]
    public async Task Register_Antwoord_BevatGeenWachtwoord()
    {
        // Arrange
        var client = factory.CreateAnonymousClient();

        // Act
        var response = await client.PostAsJsonAsync("/api/auth/register", new RegisterDto(NieuwEmail(), PortfolioApiFactory.TestPassword));
        var body = await response.Content.ReadAsStringAsync();

        // Assert
        Assert.DoesNotContain(PortfolioApiFactory.TestPassword, body);
        Assert.DoesNotContain("passwordHash", body, StringComparison.OrdinalIgnoreCase);
    }

    [Fact]
    public async Task Register_ZelfdeEmailTweeKeer_Geeft400()
    {
        // Arrange
        var client = factory.CreateAnonymousClient();
        var dto = new RegisterDto(NieuwEmail(), PortfolioApiFactory.TestPassword);
        (await client.PostAsJsonAsync("/api/auth/register", dto)).EnsureSuccessStatusCode();

        // Act
        var response = await client.PostAsJsonAsync("/api/auth/register", dto);

        // Assert
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
    }

    [Fact]
    public async Task Register_ZwakWachtwoord_Geeft400()
    {
        // Arrange
        var client = factory.CreateAnonymousClient();

        // Act
        var response = await client.PostAsJsonAsync("/api/auth/register", new RegisterDto(NieuwEmail(), "abc"));

        // Assert
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
    }

    [Fact]
    public async Task Register_ZonderEmail_Geeft400()
    {
        // Arrange
        var client = factory.CreateAnonymousClient();

        // Act
        var response = await client.PostAsJsonAsync("/api/auth/register", new RegisterDto("", PortfolioApiFactory.TestPassword));

        // Assert
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
    }

    // ---------- Login ----------

    [Fact]
    public async Task Login_GeldigeGegevens_Geeft200EnZetAuthenticatiecookie()
    {
        // Arrange
        var client = factory.CreateAnonymousClient();
        var email = NieuwEmail();
        (await client.PostAsJsonAsync("/api/auth/register", new RegisterDto(email, PortfolioApiFactory.TestPassword))).EnsureSuccessStatusCode();

        // Act
        var response = await client.PostAsJsonAsync("/api/auth/login", new LoginDto(email, PortfolioApiFactory.TestPassword));

        // Assert
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        Assert.True(response.Headers.TryGetValues("Set-Cookie", out var cookies));
        var authCookie = Assert.Single(cookies, c => c.StartsWith("Portfolio.Auth="));
        Assert.Contains("httponly", authCookie, StringComparison.OrdinalIgnoreCase);
    }

    [Fact]
    public async Task Login_VerkeerdWachtwoord_Geeft401()
    {
        // Arrange
        var client = factory.CreateAnonymousClient();
        var email = NieuwEmail();
        (await client.PostAsJsonAsync("/api/auth/register", new RegisterDto(email, PortfolioApiFactory.TestPassword))).EnsureSuccessStatusCode();

        // Act
        var response = await client.PostAsJsonAsync("/api/auth/login", new LoginDto(email, "Fout123!"));

        // Assert
        Assert.Equal(HttpStatusCode.Unauthorized, response.StatusCode);
        Assert.False(response.Headers.Contains("Set-Cookie"));
    }

    [Fact]
    public async Task Login_OnbekendeGebruiker_Geeft401()
    {
        // Arrange
        var client = factory.CreateAnonymousClient();

        // Act
        var response = await client.PostAsJsonAsync("/api/auth/login", new LoginDto(NieuwEmail(), PortfolioApiFactory.TestPassword));

        // Assert
        Assert.Equal(HttpStatusCode.Unauthorized, response.StatusCode);
    }

    // ---------- Me en logout ----------

    [Fact]
    public async Task Me_ZonderLogin_Geeft401()
    {
        // Arrange
        var client = factory.CreateAnonymousClient();

        // Act
        var response = await client.GetAsync("/api/auth/me");

        // Assert
        Assert.Equal(HttpStatusCode.Unauthorized, response.StatusCode);
    }

    [Fact]
    public async Task Me_NaLogin_GeeftEmailEnRollen()
    {
        // Arrange
        var client = await factory.CreateLoggedInClientAsync(Roles.Editor);

        // Act
        var user = await client.GetFromJsonAsync<UserInfoDto>("/api/auth/me");

        // Assert
        Assert.NotNull(user);
        Assert.EndsWith("@test.nl", user.Email);
        Assert.Contains(Roles.Gast, user.Roles);
        Assert.Contains(Roles.Editor, user.Roles);
    }

    [Fact]
    public async Task Logout_NaLogin_VerwijdertDeSessie()
    {
        // Arrange
        var client = await factory.CreateLoggedInClientAsync(Roles.Gast);
        Assert.Equal(HttpStatusCode.OK, (await client.GetAsync("/api/auth/me")).StatusCode);

        // Act
        var logout = await client.PostAsync("/api/auth/logout", content: null);

        // Assert
        Assert.Equal(HttpStatusCode.NoContent, logout.StatusCode);
        Assert.Equal(HttpStatusCode.Unauthorized, (await client.GetAsync("/api/auth/me")).StatusCode);
    }

    // ---------- Rolwijziging ----------

    [Fact]
    public async Task Rolwijziging_GeldtPasNaOpnieuwInloggen()
    {
        // Arrange: een Gast die nog niet mag schrijven
        var client = factory.CreateAnonymousClient();
        var email = NieuwEmail();
        (await client.PostAsJsonAsync("/api/auth/register", new RegisterDto(email, PortfolioApiFactory.TestPassword))).EnsureSuccessStatusCode();
        await PortfolioApiFactory.LoginAsync(client, email);
        var voorWijziging = await client.PostAsJsonAsync("/api/projects", TestData.NewProject());
        Assert.Equal(HttpStatusCode.Forbidden, voorWijziging.StatusCode);

        // Act 1: rol wijzigen in de database (zoals in de README), maar nog niet opnieuw inloggen
        await factory.AddRoleAsync(email, Roles.Editor);
        var metOudeCookie = await client.PostAsJsonAsync("/api/projects", TestData.NewProject());

        // Assert 1: de oude cookie bevat de oude rollen, dus nog steeds 403
        Assert.Equal(HttpStatusCode.Forbidden, metOudeCookie.StatusCode);

        // Act 2: opnieuw inloggen
        await PortfolioApiFactory.LoginAsync(client, email);
        var naOpnieuwInloggen = await client.PostAsJsonAsync("/api/projects", TestData.NewProject());

        // Assert 2: nu zit Editor in de cookie
        Assert.Equal(HttpStatusCode.Created, naOpnieuwInloggen.StatusCode);
    }

    // ---------- Rollen seeden ----------

    [Fact]
    public async Task RoleSeeder_MaaktDrieRollenAan_EnIsHerhaalbaar()
    {
        // Arrange
        using var scope = factory.Services.CreateScope();

        // Act: de factory heeft al geseed; nogmaals uitvoeren mag geen duplicaten maken
        await RoleSeeder.SeedRolesAsync(scope.ServiceProvider);
        var roleManager = scope.ServiceProvider.GetRequiredService<RoleManager<IdentityRole>>();
        var namen = await roleManager.Roles.Select(r => r.Name).ToListAsync();

        // Assert
        Assert.Equal(3, namen.Count);
        Assert.Contains(Roles.Gast, namen);
        Assert.Contains(Roles.Editor, namen);
        Assert.Contains(Roles.Admin, namen);
    }
}
