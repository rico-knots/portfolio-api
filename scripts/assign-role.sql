-- Lokaal script om een bestaande gebruiker de rol Editor of Admin te geven.
-- Bevat geen wachtwoorden of sleutels. Pas alleen @Email en @Role aan en voer uit op de database PortfolioDb
-- (bijvoorbeeld in de Query Console van Rider of in SSMS).
-- Daarna moet de gebruiker opnieuw inloggen, want rollen staan als claims in de cookie.

USE PortfolioDb;

DECLARE @Email NVARCHAR(256) = 'jouw@emailadres.nl';
DECLARE @Role  NVARCHAR(256) = 'Editor';   -- 'Editor' of 'Admin'

INSERT INTO AspNetUserRoles (UserId, RoleId)
SELECT u.Id, r.Id
FROM AspNetUsers u
CROSS JOIN AspNetRoles r
WHERE u.NormalizedEmail = UPPER(@Email)
  AND r.NormalizedName  = UPPER(@Role)
  AND NOT EXISTS (SELECT 1 FROM AspNetUserRoles ur WHERE ur.UserId = u.Id AND ur.RoleId = r.Id);

UPDATE AspNetUsers SET SecurityStamp = CONVERT(NVARCHAR(36), NEWID()) WHERE NormalizedEmail = UPPER(@Email);

SELECT u.Email, r.Name AS Rol
FROM AspNetUsers u
JOIN AspNetUserRoles ur ON ur.UserId = u.Id
JOIN AspNetRoles r ON r.Id = ur.RoleId
WHERE u.NormalizedEmail = UPPER(@Email);
