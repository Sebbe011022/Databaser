CREATE DATABASE Bokhandel;
GO

USE Bokhandel;
GO


/* =========================
   Författare
========================= */

CREATE TABLE Forfattare
(
    Id INT PRIMARY KEY IDENTITY(1,1),
    Fornamn NVARCHAR(50) NOT NULL,
    Efternamn NVARCHAR(50) NOT NULL,
    Fodelsedatum DATE
);

GO


/* =========================
   Böcker
========================= */

CREATE TABLE Bocker
(
    ISBN13 CHAR(13) PRIMARY KEY,
    Titel NVARCHAR(100) NOT NULL,
    Sprak NVARCHAR(30),
    Pris DECIMAL(10,2),
    Utgivningsdatum DATE,
    ForfattareId INT NOT NULL,

    FOREIGN KEY (ForfattareId)
    REFERENCES Forfattare(Id)
);

GO


/* =========================
   Butiker
========================= */

CREATE TABLE Butiker
(
    Id INT PRIMARY KEY IDENTITY(1,1),
    Butiksnamn NVARCHAR(100),
    Adress NVARCHAR(100),
    Stad NVARCHAR(50)
);

GO


/* =========================
   LagerSaldo
========================= */

CREATE TABLE LagerSaldo
(
    ButikId INT,
    ISBN13 CHAR(13),
    Antal INT NOT NULL,

    PRIMARY KEY (ButikId, ISBN13),

    FOREIGN KEY (ButikId)
    REFERENCES Butiker(Id),

    FOREIGN KEY (ISBN13)
    REFERENCES Bocker(ISBN13)
);

GO


/* =========================
   Kunder
========================= */

CREATE TABLE Kunder
(
    Id INT PRIMARY KEY IDENTITY(1,1),
    Fornamn NVARCHAR(50),
    Efternamn NVARCHAR(50),
    Email NVARCHAR(100)
);

GO


/* =========================
   Ordrar
========================= */

CREATE TABLE Ordrar
(
    Id INT PRIMARY KEY IDENTITY(1,1),
    KundId INT,
    Orderdatum DATE,

    FOREIGN KEY (KundId)
    REFERENCES Kunder(Id)
);

GO
USE Bokhandel;
GO


/* =========================
   Författare
========================= */

INSERT INTO Forfattare (Fornamn, Efternamn, Fodelsedatum)
VALUES
('Astrid', 'Lindgren', '1907-11-14'),
('J.K.', 'Rowling', '1965-07-31'),
('Stephen', 'King', '1947-09-21'),
('George', 'Orwell', '1903-06-25');

GO


/* =========================
   Böcker
========================= */

INSERT INTO Bocker
(ISBN13, Titel, Sprak, Pris, Utgivningsdatum, ForfattareId)
VALUES
('9780000000001', 'Pippi Langstrump', 'Svenska', 129.00, '1945-01-01', 1),
('9780000000002', 'Emil i Lonneberga', 'Svenska', 139.00, '1963-01-01', 1),
('9780000000003', 'Harry Potter 1', 'Engelska', 199.00, '1997-06-26', 2),
('9780000000004', 'Harry Potter 2', 'Engelska', 209.00, '1998-07-02', 2),
('9780000000005', 'The Shining', 'Engelska', 179.00, '1977-01-28', 3),
('9780000000006', 'IT', 'Engelska', 189.00, '1986-09-15', 3),
('9780000000007', '1984', 'Engelska', 149.00, '1949-06-08', 4),
('9780000000008', 'Animal Farm', 'Engelska', 119.00, '1945-08-17', 4),
('9780000000009', 'Carrie', 'Engelska', 159.00, '1974-04-05', 3),
('9780000000010', 'Ronja Rovardotter', 'Svenska', 149.00, '1981-01-01', 1);

GO


/* =========================
   Butiker
========================= */

INSERT INTO Butiker (Butiksnamn, Adress, Stad)
VALUES
('Bokhuset', 'Storgatan 1', 'Stockholm'),
('Las & Lar', 'Kungsgatan 5', 'Goteborg'),
('Bokcenter', 'Torget 3', 'Malmo');

GO


/* =========================
   LagerSaldo
========================= */

INSERT INTO LagerSaldo (ButikId, ISBN13, Antal)
VALUES
(1, '9780000000001', 10),
(1, '9780000000003', 5),
(1, '9780000000005', 8),
(2, '9780000000002', 7),
(2, '9780000000004', 6),
(2, '9780000000006', 4),
(3, '9780000000007', 9),
(3, '9780000000008', 12),
(3, '9780000000009', 3),
(1, '9780000000010', 11);

GO


/* =========================
   Kunder
========================= */

INSERT INTO Kunder (Fornamn, Efternamn, Email)
VALUES
('Sebastian', 'Karlsson', 'sebastian@mail.com'),
('Anna', 'Svensson', 'anna@mail.com');

GO


/* =========================
   Ordrar
========================= */

INSERT INTO Ordrar (KundId, Orderdatum)
VALUES
(1, GETDATE()),
(2, GETDATE());

GO
USE Bokhandel;
GO

CREATE VIEW TitlarPerForfattare AS
SELECT
    f.Fornamn + ' ' + f.Efternamn AS Namn,
    DATEDIFF(YEAR, f.Fodelsedatum, GETDATE()) AS Alder,
    COUNT(b.ISBN13) AS Titlar,
    SUM(b.Pris * ls.Antal) AS Lagervarde
FROM Forfattare f
JOIN Bocker b
    ON f.Id = b.ForfattareId
JOIN LagerSaldo ls
    ON b.ISBN13 = ls.ISBN13
GROUP BY
    f.Fornamn,
    f.Efternamn,
    f.Fodelsedatum;

GO
SELECT * FROM TitlarPerForfattare;
GO