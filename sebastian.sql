USE everyloop;
GO


/* =========================
   MoonMissions
========================= */

DROP TABLE IF EXISTS SuccessfulMissions;
GO

SELECT
    Spacecraft,
    [Launch date],
    [Carrier rocket],
    Operator,
    [Mission type]
INTO SuccessfulMissions
FROM dbo.MoonMissions
WHERE Outcome = 'Successful';

GO


UPDATE SuccessfulMissions
SET Operator = LTRIM(RTRIM(Operator));

GO


SELECT
    Operator,
    [Mission type],
    COUNT(*) AS [Mission count]
FROM SuccessfulMissions
GROUP BY Operator, [Mission type]
HAVING COUNT(*) > 1
ORDER BY Operator, [Mission type];

GO



/* =========================
   Users
========================= */

DROP TABLE IF EXISTS NewUsers;
GO

SELECT
    Id,
    FirstName + ' ' + LastName AS Name,
    UserName,
    Password,
    Email,
    CASE
        WHEN CAST(SUBSTRING(Id, LEN(Id)-1, 1) AS INT) % 2 = 0
            THEN 'Female'
        ELSE 'Male'
    END AS Gender
INTO NewUsers
FROM dbo.Users;

GO


SELECT
    UserName,
    COUNT(*) AS Duplicates
FROM NewUsers
GROUP BY UserName
HAVING COUNT(*) > 1;

GO


WITH DuplicateUsers AS
(
    SELECT *,
           ROW_NUMBER() OVER(PARTITION BY UserName ORDER BY Id) AS rn
    FROM NewUsers
)
UPDATE DuplicateUsers
SET UserName = LEFT(UserName, 5) + CAST(rn AS VARCHAR)
WHERE rn > 1;

GO


DELETE FROM NewUsers
WHERE Gender = 'Female'
AND CAST(LEFT(Id, 2) AS INT) < 70;

GO





/* =========================
   Company (Joins)
========================= */

SELECT
    p.Id,
    p.ProductName AS Product,
    s.CompanyName AS Supplier,
    c.CategoryName AS Category
FROM company.products p
JOIN company.suppliers s
    ON p.SupplierId = s.Id
JOIN company.categories c
    ON p.CategoryId = c.Id;

GO



SELECT
    r.RegionDescription,
    COUNT(DISTINCT et.EmployeeId) AS NumberOfEmployees
FROM company.regions r
JOIN company.territories t
    ON r.Id = t.RegionId
JOIN company.employee_territory et
    ON t.Id = et.TerritoryId
GROUP BY r.RegionDescription;