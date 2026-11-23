using System.Security.Claims;
using Microsoft.AspNetCore.Identity;
using PortfolioApi.Dtos.Auth;
using PortfolioApi.Security;

namespace PortfolioApi.Services;

public class AuthService(
    UserManager<IdentityUser> userManager,
    SignInManager<IdentityUser> signInManager) : IAuthService
{
    public async Task<RegisterResult> RegisterAsync(RegisterDto dto)
    {
        if (string.IsNullOrWhiteSpace(dto.Email) || string.IsNullOrWhiteSpace(dto.Password))
        {
            return RegisterResult.Failure(["E-mailadres en wachtwoord zijn verplicht."]);
        }

        var user = new IdentityUser { UserName = dto.Email, Email = dto.Email };

        var createResult = await userManager.CreateAsync(user, dto.Password);
        if (!createResult.Succeeded)
        {
            return RegisterResult.Failure(createResult.Errors.Select(e => e.Description));
        }

        var roleResult = await userManager.AddToRoleAsync(user, Roles.Gast);
        if (!roleResult.Succeeded)
        {
            await userManager.DeleteAsync(user);
            return RegisterResult.Failure(roleResult.Errors.Select(e => e.Description));
        }

        return RegisterResult.Success(new UserInfoDto(user.Email!, [Roles.Gast]));
    }

    public async Task<UserInfoDto?> LoginAsync(LoginDto dto)
    {
        if (string.IsNullOrWhiteSpace(dto.Email) || string.IsNullOrWhiteSpace(dto.Password))
        {
            return null;
        }

        var user = await userManager.FindByEmailAsync(dto.Email);
        if (user is null)
        {
            return null;
        }

        var result = await signInManager.PasswordSignInAsync(
            user, dto.Password, isPersistent: false, lockoutOnFailure: true);
        if (!result.Succeeded)
        {
            return null;
        }

        var roles = await userManager.GetRolesAsync(user);
        return new UserInfoDto(user.Email!, roles.ToList());
    }

    public Task LogoutAsync() => signInManager.SignOutAsync();

    public UserInfoDto GetUserInfo(ClaimsPrincipal principal) =>
        new(
            principal.Identity?.Name ?? string.Empty,
            principal.FindAll(ClaimTypes.Role).Select(c => c.Value).ToList());
}
