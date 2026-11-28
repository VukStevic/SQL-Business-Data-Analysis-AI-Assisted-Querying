/*
Demonstrates common data-quality checks:
- NULL checks
- Duplicate detection
- Orphan/reference checks
- Invalid values
- Reconciliation of detail totals to order totals
Dialect: SQL Server (T-SQL)
*/

USE SQLDemo;
GO

-- 1. Check required customer attributes for NULL values.
SELECT *
FROM dbo.Customers
WHERE CustomerName IS NULL
   OR SignupDate IS NULL;

-- 2. Duplicate check for a business key (customer name + city).
SELECT
    CustomerName,
    City,
    COUNT(*) AS DuplicateCount
FROM dbo.Customers
GROUP BY CustomerName, City
HAVING COUNT(*) > 1;

-- 3. Check for order items without a matching order or product.
-- Foreign keys should prevent these records, but the check is useful
-- when validating imported/staged data.
SELECT oi.*
FROM dbo.OrderItems AS oi
LEFT JOIN dbo.Orders AS o
    ON o.OrderID = oi.OrderID
LEFT JOIN dbo.Products AS p
    ON p.ProductID = oi.ProductID
WHERE o.OrderID IS NULL
   OR p.ProductID IS NULL;

-- 4. Check for invalid quantities or prices.
SELECT *
FROM dbo.OrderItems
WHERE Quantity <= 0
   OR UnitPrice < 0;

-- 5. Reconcile order totals calculated from detail rows.
-- This example calculates the total independently from the order header.
SELECT
    o.OrderID,
    o.Status,
    SUM(oi.Quantity * oi.UnitPrice) AS CalculatedOrderTotal
FROM dbo.Orders AS o
LEFT JOIN dbo.OrderItems AS oi
    ON oi.OrderID = o.OrderID
GROUP BY o.OrderID, o.Status
ORDER BY o.OrderID;

-- 6. Compare total detail value with the sum of individual order totals.
WITH OrderTotals AS (
    SELECT
        o.OrderID,
        SUM(oi.Quantity * oi.UnitPrice) AS OrderTotal
    FROM dbo.Orders AS o
    INNER JOIN dbo.OrderItems AS oi
        ON oi.OrderID = o.OrderID
    WHERE o.Status = 'Completed'
    GROUP BY o.OrderID
)
SELECT
    SUM(OrderTotal) AS TotalCompletedOrderValue
FROM OrderTotals;
GO
