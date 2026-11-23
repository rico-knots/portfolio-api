# Portfolio backend

Backend voor mijn portfoliosite: een ASP.NET Core Web API met CRUD voor projecten en blogposts, opgeslagen in SQL Server via EF Core. Schrijven is beveiligd met ASP.NET Core Identity (cookie-authenticatie en rollen).

## Overzicht

- **.NET-versie:** 10.0 (SDK 10.0.1xx)
- **API-stijl:** Minimal API
- **Codestructuur:** gelaagd (Endpoints, Services, Data) in één Web API-project, plus een apart testproject
- **Database:** SQL Server 2022 (Docker), via EF Core. De database wordt aangemaakt met **migraties** (`dotnet ef database update`)
- **Authenticatie en autorisatie:** ASP.NET Core Identity met EF Core, authenticatiecookie, rollen Gast, Editor en Admin
- **Documentatie/testen:** Swagger UI (Swashbuckle.AspNetCore) en xUnit-tests

## Repository-indeling

```
portfolio-api/
├── PortfolioApi.slnx          solution (of PortfolioApi.sln)
├── coverlet.runsettings       instellingen voor code coverage
├── scripts/assign-role.sql    lokaal script om Editor/Admin toe te kennen
├── PortfolioApi/              de Web API
│   ├── Program.cs             DI, Identity, autorisatie, CORS, Swagger en routes
│   ├── Endpoints/             HTTP-laag (Minimal API-routes, resultaattypen, autorisatieregels)
│   ├── Services/              applicatielogica en mapping tussen entiteit en DTO
│   ├── Data/                  AppDbContext (IdentityDbContext), RoleSeeder en Migrations
│   ├── Models/                EF Core-entiteiten (Project, Blogpost)
│   ├── Dtos/                  invoer- en uitvoer-DTO's (Projects, Blogposts, Auth)
│   └── Security/              rolnamen en policy-namen als constanten
└── PortfolioApi.Tests/        xUnit-testproject
    ├── Services/              unit tests van de services
    ├── Endpoints/             integratietests van de routes, inclusief 401/403
    └── Infrastructure/        testdatabase, WebApplicationFactory en testdata
```

Een request loopt als volgt: **Swagger UI → Endpoints → Services → AppDbContext → SQL Server**, en komt als DTO in JSON terug. Endpoints gebruiken de DbContext niet rechtstreeks en geen enkel endpoint ontvangt of verzendt een entiteit.

## Endpoints

| Methode | Route | Wie mag dit? |
|---|---|---|
| GET | `/api/projects`, `/api/projects/{id}` | iedereen |
| GET | `/api/blogposts`, `/api/blogposts/{id}` | iedereen |
| POST, PUT, DELETE | `/api/projects`, `/api/projects/{id}` | Editor of Admin |
| POST, PUT, DELETE | `/api/blogposts`, `/api/blogposts/{id}` | Editor of Admin |
| POST | `/api/auth/register` | iedereen |
| POST | `/api/auth/login` | iedereen |
| POST | `/api/auth/logout` | ingelogde gebruiker |
| GET | `/api/auth/me` | ingelogde gebruiker |

Statuscodes: een schrijfverzoek zonder geldige login geeft **401**, een ingelogde gebruiker zonder rol Editor of Admin geeft **403**, een onbekend id geeft **404**.

## De applicatie starten

### Vereisten

- [.NET 10 SDK](https://dotnet.microsoft.com/download) (`dotnet --version`)
- Docker (of SQL Server Express/LocalDB op Windows)
- EF Core CLI: `dotnet tool install --global dotnet-ef` (zorg dat `~/.dotnet/tools` in je `PATH` staat)

### 1. SQL Server starten (Docker)

Kies zelf een sterk wachtwoord (minimaal 8 tekens, hoofdletter, kleine letter, cijfer en teken). Dit wachtwoord staat **niet** in de repository.

```bash
docker run -d --name sql \
  -e "ACCEPT_EULA=Y" \
  -e "MSSQL_SA_PASSWORD=<WACHTWOORD>" \
  -p 1433:1433 \
  -v sqldata:/var/opt/mssql \
  --restart unless-stopped \
  mcr.microsoft.com/mssql/server:2022-latest
```

Op Arch Linux installeer je Docker met `sudo pacman -S docker`, daarna `sudo systemctl enable --now docker` en `sudo usermod -aG docker $USER` (opnieuw inloggen).

### 2. Connectionstring instellen (buiten de repository)

De connectionstring bevat een wachtwoord en staat daarom **niet** in `appsettings.json`. Gebruik **user secrets** (in de map `PortfolioApi/`):

```bash
cd PortfolioApi
dotnet user-secrets set "ConnectionStrings:DefaultConnection" "Server=localhost,1433;Database=PortfolioDb;User Id=sa;Password=<WACHTWOORD>;TrustServerCertificate=True"
```

Alternatief is een omgevingsvariabele: `ConnectionStrings__DefaultConnection`.

Voorbeeld voor SQL Server Express op Windows (geen wachtwoord, Windows-authenticatie):
`Server=localhost\SQLEXPRESS;Database=PortfolioDb;Trusted_Connection=True;TrustServerCertificate=True`

Zonder connectionstring start de app met een duidelijke foutmelding.

### 3. Database aanmaken (migraties)

In de map `PortfolioApi/`:

```bash
dotnet ef database update
```

Dit maakt `PortfolioDb` aan met de tabellen `Projects`, `Blogposts` en de Identity-tabellen (`AspNetUsers`, `AspNetRoles`, `AspNetUserRoles`, ...).

### 4. Starten

```bash
dotnet run
```

Open Swagger UI op de URL uit de console plus `/swagger`, bijvoorbeeld `http://localhost:5141/swagger`. Bij het opstarten worden de rollen Gast, Editor en Admin aangemaakt als ze nog niet bestaan.

## Authenticatie en autorisatie

### Werking

- **Registreren:** `POST /api/auth/register` met `{ "email": "...", "password": "..." }`. De route gebruikt `UserManager`; elke nieuwe gebruiker krijgt de rol **Gast**. Wachtwoorden worden door Identity gehasht opgeslagen, nooit leesbaar.
- **Inloggen:** `POST /api/auth/login`. Bij succes zet de API een **authenticatiecookie** (`Portfolio.Auth`, `HttpOnly`, `SameSite=Lax`). In Swagger UI stuurt de browser die cookie automatisch mee bij volgende requests.
- **Autorisatie:** de policy `CanWrite` vereist de rol **Editor** of **Admin**. Admin staat expliciet in de regel (`RequireRole(Roles.Editor, Roles.Admin)`). De API controleert dit zelf op de schrijfroutes.
- **401 en 403:** Identity stuurt standaard door naar een loginpagina. Voor een API is dat aangepast naar `401` (niet ingelogd) en `403` (geen rechten).

### Editor of Admin worden (handmatig)

Editor en Admin worden niet via de API toegekend, maar lokaal in de database:

1. Registreer en log in zoals hierboven (je krijgt de rol Gast).
2. Open `scripts/assign-role.sql`, pas `@Email` en `@Role` aan en voer het uit op `PortfolioDb` (Query Console in Rider of SSMS). Het script bevat geen wachtwoorden of sleutels.
3. **Log opnieuw in** (`POST /api/auth/login`).

**Waarom opnieuw inloggen?** De rollen worden bij het inloggen als claims in de cookie gezet. Een rol die daarna in de database wijzigt, zit pas in de cookie na een nieuwe login. Dit is getest (`Rolwijziging_GeldtPasNaOpnieuwInloggen`).

### Geheimen

- Geen wachtwoorden of sleutels in de repository: de connectionstring staat in user secrets of een omgevingsvariabele, en in `scripts/assign-role.sql` staat alleen een voorbeeld e-mailadres.
- Identity bewaart de sleutels voor de cookie zelf (Data Protection); die staan niet in de repository.

### Voorbereiding op de SPA

De latere React-frontend kan zich via `POST /api/auth/login` aanmelden (met `credentials: "include"`) en daarna `GET /api/auth/me` aanroepen voor de huidige gebruiker en rollen. CORS staat aan voor de origins uit `Cors:AllowedOrigins` in `appsettings.json` (standaard `http://localhost:5173`), met `AllowCredentials`. Er is bewust geen `AllowAnyOrigin`.

## Testen

Het testproject `PortfolioApi.Tests` (xUnit) staat in dezelfde solution.

```bash
dotnet test
```

De tests hebben geen SQL Server of connectionstring nodig. Ze gebruiken **SQLite in-memory** als testdatabase; dit is alleen voor tests, de applicatie zelf gebruikt SQL Server. Elke test is opgebouwd in **Arrange, Act, Assert** (met commentaar als markering).

| Soort | Bestanden | Wat wordt getest |
|---|---|---|
| Unit tests (services) | `Services/ProjectServiceTests`, `BlogpostServiceTests` | GetAll, GetById, Create, Update en Delete, voor bestaande en onbekende id's, inclusief controle dat gegevens echt in de database staan |
| Integratietests (routes) | `Endpoints/ProjectEndpointsTests`, `BlogpostEndpointsTests` | alle 5 routes per resource via HTTP: anoniem lezen (200/404), schrijven als anoniem (401), als Gast (403), als Editor en Admin (201/204), onbekend id (404), en na DELETE geeft GET 404 |
| Integratietests (auth) | `Endpoints/AuthEndpointsTests` | registratie (rol Gast, dubbel e-mailadres, zwak wachtwoord), login (cookie, fout wachtwoord), `me`, logout, rolwijziging pas na opnieuw inloggen, rollen seeden |

### Coverage en onderbouwing

```bash
dotnet test --collect:"XPlat Code Coverage" --settings coverlet.runsettings

dotnet tool install --global dotnet-reportgenerator-globaltool
reportgenerator -reports:"**/coverage.cobertura.xml" -targetdir:coveragereport -reporttypes:Html
```

Open daarna `coveragereport/index.html`.

- **Wat is gedekt:** alle methoden van `ProjectService` en `BlogpostService`, alle routes in `ProjectEndpoints`, `BlogpostEndpoints` en `AuthEndpoints` (succespad én geweigerde verzoeken), `AuthService` en `RoleSeeder`.
- **Bewust niet gemeten:** de gegenereerde EF Core-migraties (`Data/Migrations`, uitgesloten in `coverlet.runsettings`). Dat is gegenereerde code zonder eigen logica.
- **Beperking:** de tests draaien op SQLite en niet op SQL Server. SQL Server-specifiek gedrag (bijvoorbeeld de migraties zelf) controleer ik handmatig met `dotnet ef database update` en Swagger UI.
- **Waarom twee niveaus:** unit tests van de services controleren de logica en de EF Core-toegang. De integratietests sturen echte HTTP-requests door de volledige pipeline (routes, authenticatie, autorisatie, DTO's), want 401 en 403 ontstaan pas daar en niet in de services.

## Datamodel aanpassen

Na het wijzigen van een entiteit maak je een nieuwe migratie en pas je die toe (in `PortfolioApi/`):

```bash
dotnet ef migrations add <Naam> -o Data/Migrations
dotnet ef database update
```

## Gebruikte packages

API: `Swashbuckle.AspNetCore`, `Microsoft.EntityFrameworkCore.SqlServer`, `Microsoft.EntityFrameworkCore.Design`, `Microsoft.AspNetCore.Identity.EntityFrameworkCore`

Tests: `xunit`, `Microsoft.AspNetCore.Mvc.Testing`, `Microsoft.EntityFrameworkCore.Sqlite`, `coverlet.collector`
