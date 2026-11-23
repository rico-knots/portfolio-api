namespace PortfolioApi.Dtos.Auth;

/// <summary>Wat de API over een gebruiker teruggeeft. Nooit het IdentityUser-object zelf, en nooit een wachtwoord(hash).</summary>
public record UserInfoDto(
    string Email,
    List<string> Roles);
