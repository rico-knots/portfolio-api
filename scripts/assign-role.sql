USE PortfolioDb;

DECLARE @Email NVARCHAR(256) = 'enricovdarend@gmail.com ';
DECLARE @Role  NVARCHAR(256) = 'Admin';   -- 'Editor' of 'Admin'

INSERT INTO AspNetUserRoles (UserId, RoleId)
SELECT u.Id, r.Id
FROM AspNetUsers u
CROSS JOIN AspNetRoles r
WHERE u.NormalizedEmail = UPPER(@Email)
  AND r.NormalizedName  = UPPER(@Role)
  AND NOT EXISTS (SELECT 1 FROM AspNetUserRoles ur WHERE ur.UserId = u.Id AND ur.RoleId = r.Id);

UPDATE AspNetUsers SET SecurityStamp = CONVERT(NVARCHAR(36), NEWID()) WHERE NormalizedEmail = UPPER(@Email); 