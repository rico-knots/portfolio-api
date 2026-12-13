using PortfolioApi.Dtos.Blogpost;
using PortfolioApi.Dtos.Project;

namespace PortfolioApi.Tests.Infrastructure;

public static class TestData
{
    public static CreateProjectDto NewProject(string title = "Portfolio API") =>
        new(title, "Een backend voor mijn portfolio", ["csharp", "api"], "", "https://github.com/student/portfolio", new DateTime(2026, 11, 1));

    public static UpdateProjectDto UpdatedProject(string title = "Portfolio API v2") =>
        new(title, "Aangepaste beschrijving", ["csharp", "efcore", "identity"], "", "https://github.com/student/portfolio-v2", new DateTime(2026, 12, 24));

    public static CreateBlogpostDto NewBlogpost(string title = "Mijn eerste post") =>
        new(title, "Inhoud van de post", new DateTime(2026, 11, 2));

    public static UpdateBlogpostDto UpdatedBlogpost(string title = "Mijn tweede post") =>
        new(title, "Aangepaste inhoud", new DateTime(2026, 12, 25));
}
