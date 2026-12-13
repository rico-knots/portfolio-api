set dotenv-load := true

# list all commands
default:
    @just --list

# build and start the whole stack on http://localhost:8080
up:
    docker compose up --build -d

# stop and remove containers, data is kept
down:
    docker compose down

# follow logs
logs:
    docker compose logs -f

# apply EF Core migrations to the compose database (run after the first `just up`)
migrate:
    dotnet ef database update --project PortfolioApi --connection "Server=localhost,1434;Database=PortfolioDb;User Id=sa;Password=$MSSQL_SA_PASSWORD;TrustServerCertificate=True"
    docker compose restart api

# replace all containers but keep the volume (persistence check)
recreate:
    docker compose down
    docker compose up --build -d

# DELETES the database volume
[confirm]
reset:
    docker compose down -v

# run backend tests
test:
    dotnet test PortfolioApi.Tests

# dev mode: run each in its own terminal
dev-api:
    dotnet run --project PortfolioApi

dev-web:
    cd client && npm run dev

# promote a user to admin role
promote email role="Admin":
    printf '%s\nGO\n' "INSERT INTO AspNetUserRoles (UserId, RoleId) SELECT u.Id, r.Id FROM AspNetUsers u, AspNetRoles r WHERE u.Email = '{{email}}' AND r.Name = '{{role}}';" | docker compose exec -T db bash -c '/opt/mssql-tools18/bin/sqlcmd -C -b -S localhost -U sa -P "$MSSQL_SA_PASSWORD" -d PortfolioDb'