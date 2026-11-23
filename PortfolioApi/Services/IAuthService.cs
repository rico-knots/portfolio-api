using System.Security.Claims;
using PortfolioApi.Dtos.Auth;

namespace PortfolioApi.Services;

public interface IAuthService
{
    Task<RegisterResult> RegisterAsync(RegisterDto dto);
    Task<UserInfoDto?> LoginAsync(LoginDto dto);
    Task LogoutAsync();
    UserInfoDto GetUserInfo(ClaimsPrincipal principal);
}
