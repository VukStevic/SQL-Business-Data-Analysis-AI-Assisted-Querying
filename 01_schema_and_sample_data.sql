/*
Project: SQL Business Data Analysis
Purpose: Create a small synthetic sales database for SQL demonstrations.
Dialect: SQL Server (T-SQL)
All data is fictional.
*/

IF DB_ID('SQLDemo') IS NULL
    CREATE DATABASE SQLDemo;
GO

USE SQLDemo;
GO

DROP TABLE IF EXISTS dbo.OrderItems;
DROP TABLE IF EXISTS dbo.Orders;
DROP TABLE IF EXISTS dbo.Products;
DROP TABLE IF EXISTS dbo.Customers;
GO

CREATE TABLE dbo.Customers (
    CustomerID   INT PRIMARY KEY,
    CustomerName NVARCHAR(100) NOT NULL,
    City         NVARCHAR(60),
    SignupDate   DATE NOT NULL
);

CREATE TABLE dbo.Products (
    ProductID   INT PRIMARY KEY,
    ProductName NVARCHAR(100) NOT NULL,
    Category    NVARCHAR(50) NOT NULL,
    UnitPrice   DECIMAL(10,2) NOT NULL CHECK (UnitPrice >= 0)
);

CREATE TABLE dbo.Orders (
    OrderID    INT PRIMARY KEY,
    CustomerID INT NOT NULL,
    OrderDate  DATE NOT NULL,
    Status     NVARCHAR(20) NOT NULL,
    CONSTRAINT FK_Orders_Customers
        FOREIGN KEY (CustomerID) REFERENCES dbo.Customers(CustomerID)
);

CREATE TABLE dbo.OrderItems (
    OrderItemID INT PRIMARY KEY,
    OrderID     INT NOT NULL,
    ProductID   INT NOT NULL,
    Quantity    INT NOT NULL CHECK (Quantity > 0),
    UnitPrice   DECIMAL(10,2) NOT NULL CHECK (UnitPrice >= 0),
    CONSTRAINT FK_OrderItems_Orders
        FOREIGN KEY (OrderID) REFERENCES dbo.Orders(OrderID),
    CONSTRAINT FK_OrderItems_Products
        FOREIGN KEY (ProductID) REFERENCES dbo.Products(ProductID)
);
GO

INSERT INTO dbo.Customers (CustomerID, CustomerName, City, SignupDate) VALUES
(1, 'Northwind Consulting', 'Belgrade', '2024-01-10'),
(2, 'Delta Retail',         'Novi Sad', '2024-02-15'),
(3, 'Blue Peak Ltd',        'Nis',      '2024-03-20'),
(4, 'Urban Market',         'Belgrade', '2024-04-05'),
(5, 'Green Office',         'Kragujevac','2024-05-12');

INSERT INTO dbo.Products (ProductID, ProductName, Category, UnitPrice) VALUES
(101, 'Laptop Stand',       'Office',      35.00),
(102, 'Wireless Keyboard',  'Electronics', 55.00),
(103, 'Monitor',            'Electronics', 180.00),
(104, 'Notebook Pack',      'Stationery',  12.00),
(105, 'Desk Lamp',          'Office',      28.00);

INSERT INTO dbo.Orders (OrderID, CustomerID, OrderDate, Status) VALUES
(1001, 1, '2025-01-05', 'Completed'),
(1002, 2, '2025-01-12', 'Completed'),
(1003, 1, '2025-02-02', 'Completed'),
(1004, 3, '2025-02-18', 'Cancelled'),
(1005, 4, '2025-03-03', 'Completed'),
(1006, 2, '2025-03-15', 'Pending'),
(1007, 5, '2025-03-22', 'Completed');

INSERT INTO dbo.OrderItems (OrderItemID, OrderID, ProductID, Quantity, UnitPrice) VALUES
(1, 1001, 101, 2, 35.00),
(2, 1001, 102, 1, 55.00),
(3, 1002, 103, 1, 180.00),
(4, 1002, 104, 5, 12.00),
(5, 1003, 105, 2, 28.00),
(6, 1003, 103, 1, 180.00),
(7, 1004, 102, 2, 55.00),
(8, 1005, 101, 1, 35.00),
(9, 1005, 104, 3, 12.00),
(10, 1006, 105, 1, 28.00),
(11, 1007, 102, 2, 55.00);
GO

-- Quick sanity check: expected row counts are 5 customers, 5 products,
-- 7 orders and 11 order items.
SELECT 'Customers' AS TableName, COUNT(*) AS RowCount FROM dbo.Customers
UNION ALL
SELECT 'Products', COUNT(*) FROM dbo.Products
UNION ALL
SELECT 'Orders', COUNT(*) FROM dbo.Orders
UNION ALL
SELECT 'OrderItems', COUNT(*) FROM dbo.OrderItems;
GO
