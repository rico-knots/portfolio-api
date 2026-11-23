using System.Net.Http.Json;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.AspNetCore.TestHost;
using Microsoft.Data.Sqlite;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;
using PortfolioApi.Data;
using PortfolioApi.Dtos.Auth;
using PortfolioApi.Security;

namespace PortfolioApi.Tests.Infrastructure;

/// <summary>
/// Start de echte API (inclusief routes, cookies en autorisatie) in het geheugen,
/// maar met SQLite in-memory in plaats van SQL Server. Per testklasse één factory en dus één database.
/// </summary>
public class PortfolioApiFactory : WebApplicationFactory<Program>
{
    public const string TestPassword = "Test123!";

    private readonly SqliteConnection _connection = new("DataSource=:memory:");

    public PortfolioApiFactory()
    {
        _connection.Open();
    }

    protected override void ConfigureWebHost(IWebHostBuilder builder)
    {
        // "Testing": Program.cs seed de rollen dan niet zelf (de tabellen bestaan nog niet), dat doen we in CreateHost.
        builder.UseEnvironment("Testing");

        builder.ConfigureTestServices(services =>
        {
            // Verwijder de SQL Server-configuratie van AppDbContext. Sinds EF Core 9 volstaat het niet om alleen
            // DbContextOptions<AppDbContext> te verwijderen, daarom alles wat AppDbContext als type-argument heeft.
            var teVerwijderen = services
                .Where(d => d.ServiceType.IsGenericType &&
                            d.ServiceType.GenericTypeArguments.Contains(typeof(AppDbContext)))
                .ToList();
            foreach (var descriptor in teVerwijderen)
            {
                services.Remove(descriptor);
            }

            services.AddDbContext<AppDbContext>(options => options.UseSqlite(_connection));
        });
    }

    protected override IHost CreateHost(IHostBuilder builder)
    {
        var host = base.CreateHost(builder);

        // Schema aanmaken en rollen seeden, zoals de echte app dat met migraties en RoleSeeder doet.
        using var scope = host.Services.CreateScope();
        scope.ServiceProvider.GetRequiredService<AppDbContext>().Database.EnsureCreated();
        RoleSeeder.SeedRolesAsync(scope.ServiceProvider).GetAwaiter().GetResult();

        return host;
    }

    /// <summary>Client zonder login. Cookies worden bijgehouden, redirects niet gevolgd (we willen de echte statuscode zien).</summary>
    public HttpClient CreateAnonymousClient() =>
        CreateClient(new WebApplicationFactoryClientOptions
        {
            AllowAutoRedirect = false,
            HandleCookies = true
        });

    /// <summary>
    /// Registreert een nieuwe gebruiker via de API (die krijgt Gast), geeft hem eventueel een extra rol
    /// (zoals je dat in de README handmatig doet) en logt daarna in. De rol zit dan in de cookie.
    /// </summary>
    public async Task<HttpClient> CreateLoggedInClientAsync(string role = Roles.Gast)
    {
        var client = CreateAnonymousClient();
        var email = $"{Guid.NewGuid():N}@test.nl";

        var register = await client.PostAsJsonAsync("/api/auth/register", new RegisterDto(email, TestPassword));
        register.EnsureSuccessStatusCode();

        if (role != Roles.Gast)
        {
            await AddRoleAsync(email, role);
        }

        await LoginAsync(client, email);
        return client;
    }

    public async Task AddRoleAsync(string email, string role)
    {
        using var scope = Services.CreateScope();
        var userManager = scope.ServiceProvider.GetRequiredService<UserManager<IdentityUser>>();
        var user = await userManager.FindByEmailAsync(email);
        var result = await userManager.AddToRoleAsync(user!, role);
        Assert.True(result.Succeeded);
    }

    public static async Task LoginAsync(HttpClient client, string email)
    {
        var login = await client.PostAsJsonAsync("/api/auth/login", new LoginDto(email, TestPassword));
        login.EnsureSuccessStatusCode();
    }

    protected override void Dispose(bool disposing)
    {
        base.Dispose(disposing);
        if (disposing)
        {
            _connection.Dispose();
        }
    }
}
