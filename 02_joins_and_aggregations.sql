/*
Demonstrates:
- INNER JOIN across related tables
- LEFT JOIN to retain customers with no orders
- GROUP BY and aggregate calculations
- HAVING to filter aggregated results
Dialect: SQL Server (T-SQL)
*/

USE SQLDemo;
GO

-- 1. Order-level detail: one row per order item.
SELECT
    o.OrderID,
    o.OrderDate,
    c.CustomerName,
    p.ProductName,
    oi.Quantity,
    oi.UnitPrice,
    oi.Quantity * oi.UnitPrice AS LineTotal
FROM dbo.Orders AS o
INNER JOIN dbo.Customers AS c
    ON c.CustomerID = o.CustomerID
INNER JOIN dbo.OrderItems AS oi
    ON oi.OrderID = o.OrderID
INNER JOIN dbo.Products AS p
    ON p.ProductID = oi.ProductID
WHERE o.Status = 'Completed'
ORDER BY o.OrderDate, o.OrderID;

-- 2. Revenue by customer.
-- Important: aggregate order-item values, not order rows, to avoid
-- accidentally multiplying totals when joining one-to-many tables.
SELECT
    c.CustomerID,
    c.CustomerName,
    COUNT(DISTINCT o.OrderID) AS CompletedOrders,
    SUM(oi.Quantity * oi.UnitPrice) AS TotalRevenue
FROM dbo.Customers AS c
INNER JOIN dbo.Orders AS o
    ON o.CustomerID = c.CustomerID
INNER JOIN dbo.OrderItems AS oi
    ON oi.OrderID = o.OrderID
WHERE o.Status = 'Completed'
GROUP BY c.CustomerID, c.CustomerName
ORDER BY TotalRevenue DESC;

-- 3. All customers, including those without completed orders.
SELECT
    c.CustomerID,
    c.CustomerName,
    COUNT(DISTINCT CASE WHEN o.Status = 'Completed' THEN o.OrderID END)
        AS CompletedOrders,
    COALESCE(SUM(CASE WHEN o.Status = 'Completed'
                      THEN oi.Quantity * oi.UnitPrice END), 0) AS TotalRevenue
FROM dbo.Customers AS c
LEFT JOIN dbo.Orders AS o
    ON o.CustomerID = c.CustomerID
LEFT JOIN dbo.OrderItems AS oi
    ON oi.OrderID = o.OrderID
GROUP BY c.CustomerID, c.CustomerName
ORDER BY TotalRevenue DESC;

-- 4. Customers with completed revenue above 100.
SELECT
    c.CustomerName,
    SUM(oi.Quantity * oi.UnitPrice) AS TotalRevenue
FROM dbo.Customers AS c
INNER JOIN dbo.Orders AS o
    ON o.CustomerID = c.CustomerID
INNER JOIN dbo.OrderItems AS oi
    ON oi.OrderID = o.OrderID
WHERE o.Status = 'Completed'
GROUP BY c.CustomerName
HAVING SUM(oi.Quantity * oi.UnitPrice) > 100;
GO
