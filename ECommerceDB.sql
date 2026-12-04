CREATE DATABASE SQLTASK;

USE SQLTASK;

-- Categories
CREATE TABLE Categories (
    Id   INT IDENTITY(1,1) PRIMARY KEY,
    Name NVARCHAR(100) NOT NULL UNIQUE
);


-- Products
-- Categories → Products : One-to-Many
CREATE TABLE Products (
    Id         INT IDENTITY(1,1) PRIMARY KEY,
    Name       NVARCHAR(100) NOT NULL,
    Price      DECIMAL(10,2) NOT NULL CHECK (Price > 0),
    StockCount INT NOT NULL CHECK (StockCount >= 0),
    CategoryId INT,
    CreatedAt  DATETIME2 DEFAULT SYSDATETIME(),

    CONSTRAINT FK_Products_Categories
        FOREIGN KEY (CategoryId) REFERENCES Categories(Id)
);


-- Customers
CREATE TABLE Customers (
    Id        INT IDENTITY(1,1) PRIMARY KEY,
    FirstName NVARCHAR(50)  NOT NULL,
    LastName  NVARCHAR(50)  NOT NULL,
    Email     NVARCHAR(150) NOT NULL UNIQUE,
    Phone     NVARCHAR(20)  NULL,
    CreatedAt DATETIME2 DEFAULT SYSDATETIME()
);


-- Orders
-- Customers → Orders : One-to-Many
CREATE TABLE Orders (
    Id          INT IDENTITY(1,1) PRIMARY KEY,
    CustomerId  INT,
    OrderDate   DATETIME2 DEFAULT SYSDATETIME(),
    Status      NVARCHAR(30) NOT NULL,
    TotalAmount DECIMAL(10,2) NOT NULL CHECK (TotalAmount >= 0),

    CONSTRAINT FK_Orders_Customers
        FOREIGN KEY (CustomerId) REFERENCES Customers(Id)
);


-- OrderItems
-- Orders → OrderItems   : One-to-Many
-- Products → OrderItems : One-to-Many
CREATE TABLE OrderItems (
    Id        INT IDENTITY(1,1) PRIMARY KEY,
    OrderId   INT,
    ProductId INT,
    Quantity  INT NOT NULL CHECK (Quantity > 0),
    UnitPrice DECIMAL(10,2) NOT NULL CHECK (UnitPrice > 0),

    CONSTRAINT FK_OrderItems_Orders
        FOREIGN KEY (OrderId) REFERENCES Orders(Id),
    CONSTRAINT FK_OrderItems_Products
        FOREIGN KEY (ProductId) REFERENCES Products(Id)
);


-- Payments
-- Orders → Payments : One-to-Zero-or-One (OrderId UNIQUE)
CREATE TABLE Payments (
    Id            INT IDENTITY(1,1) PRIMARY KEY,
    OrderId       INT UNIQUE,
    Amount        DECIMAL(10,2) NOT NULL CHECK (Amount > 0),
    PaymentDate   DATETIME2 DEFAULT SYSDATETIME(),
    PaymentMethod NVARCHAR(30) NOT NULL,
    PaymentStatus NVARCHAR(30) NOT NULL,

    CONSTRAINT FK_Payments_Orders
        FOREIGN KEY (OrderId) REFERENCES Orders(Id)
);


--bütün Foreign Key-lər
SELECT
    fk.name                              AS ForeignKeyName,
    OBJECT_NAME(fk.parent_object_id)     AS ChildTable,
    COL_NAME(fkc.parent_object_id, fkc.parent_column_id)         AS ChildColumn,
    OBJECT_NAME(fk.referenced_object_id) AS ParentTable,
    COL_NAME(fkc.referenced_object_id, fkc.referenced_column_id) AS ParentColumn
FROM sys.foreign_keys fk
JOIN sys.foreign_key_columns fkc ON fk.object_id = fkc.constraint_object_id
ORDER BY ChildTable;


-- 3.1. Kateqoriyalar
INSERT INTO Categories (Name) VALUES
(N'Elektronika'),
(N'Geyim'),
(N'Kitablar'),
(N'Ev və Mətbəx'),
(N'İdman');


-- 3.2. Məhsullar
INSERT INTO Products (Name, Price, StockCount, CategoryId) VALUES
(N'Noutbuk Lenovo',           1450.00, 12, 1),
(N'Smartfon Samsung',          899.99,  8, 1),
(N'Qulaqlıq Sony',             149.50, 25, 1),
(N'Klaviatura Logitech',        75.00,  5, 1),
(N'Kişi köynəyi',               45.00, 40, 2),
(N'Qadın paltosu',             220.00,  7, 2),
(N'İdman ayaqqabısı',          130.00, 15, 5),
(N'C# Proqramlaşdırma kitabı',  35.00, 30, 3),
(N'SQL Server bələdçisi',       42.50,  3, 3),
(N'Əli və Nino romanı',         18.00, 50, 3),
(N'Qəhvə maşını',              320.00,  6, 4),
(N'Qab dəsti',                  95.00, 20, 4),
(N'Blender',                   110.00,  9, 4),
(N'Yoqa xalçası',               28.00, 35, 5),
(N'Qantel dəsti',               85.00, 11, 5),
(N'Velosiped',                 650.00,  4, 5);


-- 3.3. Müştərilər 
INSERT INTO Customers (FirstName, LastName, Email, Phone) VALUES
(N'Əli',   N'Məmmədov',  N'ali.mammadov@gmail.com',      N'+994501112233'),
(N'Leyla', N'Həsənova',  N'leyla.hasanova@code.edu.az',  N'+994552223344'),
(N'Rəşad', N'Quliyev',   N'rashad.guliyev@mail.ru',      NULL),
(N'Aysel', N'Əliyeva',   N'aysel.aliyeva@outlook.com',   N'+994704445566'),
(N'Murad', N'İsmayılov', N'murad.ismayilov@code.edu.az', N'+994515556677'),
(N'Günel', N'Kərimova',  N'gunel.kerimova@yahoo.com',    N'+994776667788');


-- 3.4. Sifarişlər (TotalAmount sonra hesablanacaq)
INSERT INTO Orders (CustomerId, OrderDate, Status, TotalAmount) VALUES
(1, DATEADD(DAY, -60, SYSDATETIME()), N'Delivered',  0),
(1, DATEADD(DAY, -20, SYSDATETIME()), N'Delivered',  0),
(2, DATEADD(DAY, -45, SYSDATETIME()), N'Delivered',  0),
(3, DATEADD(DAY, -10, SYSDATETIME()), N'Shipped',    0),
(2, DATEADD(DAY,  -5, SYSDATETIME()), N'Processing', 0),
(4, DATEADD(DAY,  -3, SYSDATETIME()), N'Pending',    0),
(5, DATEADD(DAY, -40, SYSDATETIME()), N'Delivered',  0),
(1, DATEADD(DAY,  -1, SYSDATETIME()), N'Pending',    0);


-- 3.5. Hər sifarişə ən azı 2 məhsul
INSERT INTO OrderItems (OrderId, ProductId, Quantity, UnitPrice) VALUES
(1, 1,  1, 1450.00), (1, 3,  2, 149.50),
(2, 8,  3,   35.00), (2, 9,  1,  42.50),
(3, 6,  1,  220.00), (3, 5,  2,  45.00),
(4, 2,  1,  899.99), (4, 4,  2,  75.00),
(5, 11, 1,  320.00), (5, 12, 1,  95.00),
(6, 7,  1,  130.00), (6, 15, 2,  85.00),
(7, 10, 6,   18.00), (7, 8,  2,  35.00), (7, 13, 1, 110.00),
(8, 3,  1,  149.50), (8, 5,  3,  45.00);


-- Sifarişlərin ümumi məbləğini OrderItems-dən hesablayırıq
UPDATE Orders
SET TotalAmount = (
    SELECT SUM(oi.Quantity * oi.UnitPrice)
    FROM OrderItems oi
    WHERE oi.OrderId = Orders.Id
);


-- 3.6. Ödənişlər (6 sifariş üçün)
INSERT INTO Payments (OrderId, Amount, PaymentMethod, PaymentStatus) VALUES
(1, 1749.00, N'Card',   N'Completed'),
(2,  147.50, N'Cash',   N'Completed'),
(3,  310.00, N'Online', N'Completed'),
(4, 1049.99, N'Card',   N'Completed'),
(5,  415.00, N'Card',   N'Pending'),
(7,  288.00, N'Online', N'Completed');


-- 3.7. Məhsulun qiymətini dəyiş
UPDATE Products
SET Price = 69.99
WHERE Id = 4;


-- 3.8. Müştərinin telefonunu yenilə
UPDATE Customers
SET Phone = N'+994503334455'
WHERE Id = 3;


-- 3.9. Məhsulun stokunu artır
UPDATE Products
SET StockCount = StockCount + 20
WHERE Id = 9;


-- 3.10. Sifarişin statusunu dəyiş
UPDATE Orders
SET Status = N'Shipped'
WHERE Id = 5;


-- 3.11. Məhsulu silməyə cəhd
BEGIN TRY
    DELETE FROM Products WHERE Id = 1;
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER()  AS ErrorNumber,
           ERROR_MESSAGE() AS ErrorMessage;
END CATCH;


-- Həll: Soft delete — məhsul silinmir, aktiv deyil kimi işarələnir.
-- OrderItems-i silmək köhnə sifarişlərin tarixçəsini pozardı.
ALTER TABLE Products
ADD IsActive BIT NOT NULL DEFAULT 1;
GO

UPDATE Products
SET IsActive = 0
WHERE Id = 1;
GO

SELECT Id, Name, IsActive FROM Products;


-- 4.1
SELECT * FROM Products;

-- 4.2
SELECT Name AS ProductName, Price FROM Products;

-- 4.3
SELECT * FROM Products WHERE Price > 100;

-- 4.4
SELECT * FROM Products WHERE StockCount < 10;

-- 4.5
SELECT * FROM Products ORDER BY Price DESC;

-- 4.6
SELECT * FROM Products WHERE Name LIKE N'%a%';

-- 4.7
SELECT p.Name AS ProductName, p.Price, c.Name AS CategoryName
FROM Products p
JOIN Categories c ON p.CategoryId = c.Id;

-- 4.8
SELECT c.Name AS CategoryName, COUNT(p.Id) AS ProductCount
FROM Categories c
LEFT JOIN Products p ON p.CategoryId = c.Id
GROUP BY c.Name;

-- 4.9
SELECT cu.FirstName, cu.LastName, COUNT(o.Id) AS OrderCount
FROM Customers cu
LEFT JOIN Orders o ON o.CustomerId = cu.Id
GROUP BY cu.Id, cu.FirstName, cu.LastName;

-- 4.10
SELECT o.Id AS OrderId, cu.FirstName AS CustomerName, o.OrderDate
FROM Orders o
JOIN Customers cu ON o.CustomerId = cu.Id;

-- 4.11
SELECT oi.OrderId, p.Name AS ProductName, oi.Quantity, oi.UnitPrice
FROM OrderItems oi
JOIN Products p ON oi.ProductId = p.Id
ORDER BY oi.OrderId;

-- 4.12 Ən çox sifariş verən müştəri
SELECT TOP 1 WITH TIES cu.FirstName, cu.LastName, COUNT(o.Id) AS OrderCount
FROM Customers cu
JOIN Orders o ON o.CustomerId = cu.Id
GROUP BY cu.Id, cu.FirstName, cu.LastName
ORDER BY COUNT(o.Id) DESC;

-- 4.13 Ən çox satılan məhsul
SELECT TOP 1 WITH TIES p.Name AS ProductName, SUM(oi.Quantity) AS TotalSold
FROM OrderItems oi
JOIN Products p ON oi.ProductId = p.Id
GROUP BY p.Id, p.Name
ORDER BY SUM(oi.Quantity) DESC;

-- 4.14 Ödənişi tamamlanmış sifarişlər
SELECT o.Id AS OrderId, o.OrderDate, o.TotalAmount, pay.PaymentMethod, pay.PaymentStatus
FROM Orders o
JOIN Payments pay ON pay.OrderId = o.Id
WHERE pay.PaymentStatus = N'Completed';

-- 4.15 Sifariş verməmiş müştərilər
SELECT cu.*
FROM Customers cu
LEFT JOIN Orders o ON o.CustomerId = cu.Id
WHERE o.Id IS NULL;

-- 4.16 Heç sifarişdə olmayan məhsullar
SELECT p.*
FROM Products p
LEFT JOIN OrderItems oi ON oi.ProductId = p.Id
WHERE oi.Id IS NULL;

-- 4.17 Hər sifarişin ümumi məbləği
SELECT OrderId, SUM(Quantity * UnitPrice) AS TotalAmount
FROM OrderItems
GROUP BY OrderId;

-- 4.18 Orta qiymətdən baha məhsullar (subquery)
SELECT *
FROM Products
WHERE Price > (SELECT AVG(Price) FROM Products);

-- 4.19 Son 30 gündəki sifarişlər
SELECT *
FROM Orders
WHERE OrderDate >= DATEADD(DAY, -30, SYSDATETIME());

-- 4.20 Ən çox gəlir gətirən kateqoriya
SELECT TOP 1 WITH TIES c.Name AS CategoryName, SUM(oi.Quantity * oi.UnitPrice) AS TotalRevenue
FROM OrderItems oi
JOIN Products p   ON oi.ProductId = p.Id
JOIN Categories c ON p.CategoryId = c.Id
GROUP BY c.Id, c.Name
ORDER BY SUM(oi.Quantity * oi.UnitPrice) DESC;
GO
