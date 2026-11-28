/*
Demonstrates basic SQL Server performance analysis.
Note: execution plans and timings depend on database size, indexes,
server configuration and SQL Server version. The sample dataset is tiny,
so performance differences may not be measurable.
*/

USE SQLDemo;
GO

-- 1. Enable actual execution plan in SSMS with Ctrl+M before running.
-- Compare the plan for the query below before and after creating the index.
SELECT
    OrderID,
    CustomerID,
    OrderDate,
    Status
FROM dbo.Orders
WHERE CustomerID = 2
  AND OrderDate >= '2025-01-01'
ORDER BY OrderDate;

-- 2. Example nonclustered index for the filter and ordering pattern.
-- Check existing indexes before creating this in a production database.
CREATE NONCLUSTERED INDEX IX_Orders_CustomerID_OrderDate
ON dbo.Orders (CustomerID, OrderDate)
INCLUDE (Status);
GO

-- 3. Re-run the same query and inspect the actual execution plan.
SELECT
    OrderID,
    CustomerID,
    OrderDate,
    Status
FROM dbo.Orders
WHERE CustomerID = 2
  AND OrderDate >= '2025-01-01'
ORDER BY OrderDate;
GO

-- 4. Prefer a sargable date range over applying a function to the column.
-- Less index-friendly pattern:
SELECT OrderID, OrderDate
FROM dbo.Orders
WHERE YEAR(OrderDate) = 2025
  AND MONTH(OrderDate) = 1;

-- Generally more index-friendly equivalent:
SELECT OrderID, OrderDate
FROM dbo.Orders
WHERE OrderDate >= '2025-01-01'
  AND OrderDate <  '2025-02-01';
GO

-- 5. Return only the columns needed instead of using SELECT *.
SELECT OrderID, OrderDate, Status
FROM dbo.Orders
WHERE Status = 'Completed';
GO
