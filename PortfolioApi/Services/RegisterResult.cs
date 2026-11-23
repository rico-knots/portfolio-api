using PortfolioApi.Dtos.Auth;

namespace PortfolioApi.Services;

public record RegisterResult(UserInfoDto? User, IReadOnlyList<string> Errors)
{
    public bool Succeeded => User is not null;

    public static RegisterResult Success(UserInfoDto user) => new(user, []);
    public static RegisterResult Failure(IEnumerable<string> errors) => new(null, errors.ToList());
}
