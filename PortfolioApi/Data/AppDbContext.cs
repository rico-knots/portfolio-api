using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Identity.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore;
using PortfolioApi.Models;

namespace PortfolioApi.Data;

// IdentityDbContext voegt de Identity-tabellen toe (AspNetUsers, AspNetRoles, AspNetUserRoles, ...)
// aan jouw eigen DbContext, zodat gebruikers en portfoliodata in dezelfde database staan.
public class AppDbContext(DbContextOptions<AppDbContext> options) : IdentityDbContext<IdentityUser>(options)
{
    public DbSet<Project> Projects => Set<Project>();
    public DbSet<Blogpost> Blogposts => Set<Blogpost>();
}
