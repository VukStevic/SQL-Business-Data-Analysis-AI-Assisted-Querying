/*
Demonstrates:
- ROW_NUMBER
- RANK and DENSE_RANK
- Running totals
- LAG for period-over-period comparison
Dialect: SQL Server (T-SQL)
*/

USE SQLDemo;
GO

-- 1. Rank customers by completed revenue.
WITH CustomerRevenue AS (
    SELECT
        c.CustomerID,
        c.CustomerName,
        SUM(oi.Quantity * oi.UnitPrice) AS Revenue
    FROM dbo.Customers AS c
    INNER JOIN dbo.Orders AS o
        ON o.CustomerID = c.CustomerID
    INNER JOIN dbo.OrderItems AS oi
        ON oi.OrderID = o.OrderID
    WHERE o.Status = 'Completed'
    GROUP BY c.CustomerID, c.CustomerName
)
SELECT
    CustomerID,
    CustomerName,
    Revenue,
    RANK() OVER (ORDER BY Revenue DESC) AS RevenueRank,
    DENSE_RANK() OVER (ORDER BY Revenue DESC) AS DenseRevenueRank
FROM CustomerRevenue
ORDER BY RevenueRank;

-- 2. Most recent order for each customer.
WITH RankedOrders AS (
    SELECT
        OrderID,
        CustomerID,
        OrderDate,
        Status,
        ROW_NUMBER() OVER (
            PARTITION BY CustomerID
            ORDER BY OrderDate DESC, OrderID DESC
        ) AS RowNum
    FROM dbo.Orders
)
SELECT OrderID, CustomerID, OrderDate, Status
FROM RankedOrders
WHERE RowNum = 1
ORDER BY CustomerID;

-- 3. Running monthly revenue.
WITH MonthlyRevenue AS (
    SELECT
        DATEFROMPARTS(YEAR(o.OrderDate), MONTH(o.OrderDate), 1) AS RevenueMonth,
        SUM(oi.Quantity * oi.UnitPrice) AS Revenue
    FROM dbo.Orders AS o
    INNER JOIN dbo.OrderItems AS oi
        ON oi.OrderID = o.OrderID
    WHERE o.Status = 'Completed'
    GROUP BY DATEFROMPARTS(YEAR(o.OrderDate), MONTH(o.OrderDate), 1)
)
SELECT
    RevenueMonth,
    Revenue,
    SUM(Revenue) OVER (
        ORDER BY RevenueMonth
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS RunningRevenue
FROM MonthlyRevenue
ORDER BY RevenueMonth;

-- 4. Month-over-month revenue movement using LAG.
WITH MonthlyRevenue AS (
    SELECT
        DATEFROMPARTS(YEAR(o.OrderDate), MONTH(o.OrderDate), 1) AS RevenueMonth,
        SUM(oi.Quantity * oi.UnitPrice) AS Revenue
    FROM dbo.Orders AS o
    INNER JOIN dbo.OrderItems AS oi
        ON oi.OrderID = o.OrderID
    WHERE o.Status = 'Completed'
    GROUP BY DATEFROMPARTS(YEAR(o.OrderDate), MONTH(o.OrderDate), 1)
)
SELECT
    RevenueMonth,
    Revenue,
    LAG(Revenue) OVER (ORDER BY RevenueMonth) AS PreviousMonthRevenue,
    Revenue - LAG(Revenue) OVER (ORDER BY RevenueMonth) AS RevenueChange
FROM MonthlyRevenue
ORDER BY RevenueMonth;
GO
