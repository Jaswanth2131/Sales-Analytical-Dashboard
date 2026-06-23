-- ============================================================
-- Sales Analytical Dashboard — Revenue Analysis
-- MySQL-Compatible Queries
-- ============================================================

-- ─────────────────────────────────────────────
-- 1. Total Revenue
-- ─────────────────────────────────────────────
SELECT 
    FORMAT(SUM(Revenue), 2) AS Total_Revenue,
    FORMAT(SUM(Cost), 2) AS Total_Cost,
    FORMAT(SUM(Profit), 2) AS Total_Profit,
    ROUND(SUM(Profit) / SUM(Revenue) * 100, 2) AS Profit_Margin_Pct
FROM Fact_Sales;

-- ─────────────────────────────────────────────
-- 2. Monthly Revenue Trend
-- ─────────────────────────────────────────────
SELECT 
    d.Year,
    d.Month,
    d.Month_Name,
    FORMAT(SUM(f.Revenue), 2) AS Monthly_Revenue,
    FORMAT(SUM(f.Profit), 2) AS Monthly_Profit,
    COUNT(DISTINCT f.Order_ID) AS Total_Orders,
    COUNT(DISTINCT f.Customer_Key) AS Unique_Customers
FROM Fact_Sales f
JOIN Dim_Date d ON f.Order_Date_Key = d.Date_Key
GROUP BY d.Year, d.Month, d.Month_Name
ORDER BY d.Year, d.Month;

-- ─────────────────────────────────────────────
-- 3. Yearly Revenue Summary
-- ─────────────────────────────────────────────
SELECT 
    d.Year,
    FORMAT(SUM(f.Revenue), 2) AS Annual_Revenue,
    FORMAT(SUM(f.Profit), 2) AS Annual_Profit,
    ROUND(SUM(f.Profit) / SUM(f.Revenue) * 100, 2) AS Profit_Margin_Pct,
    COUNT(DISTINCT f.Order_ID) AS Total_Orders,
    COUNT(DISTINCT f.Customer_Key) AS Unique_Customers
FROM Fact_Sales f
JOIN Dim_Date d ON f.Order_Date_Key = d.Date_Key
GROUP BY d.Year
ORDER BY d.Year;

-- ─────────────────────────────────────────────
-- 4. Revenue by Category
-- ─────────────────────────────────────────────
SELECT 
    p.Category,
    FORMAT(SUM(f.Revenue), 2) AS Category_Revenue,
    FORMAT(SUM(f.Profit), 2) AS Category_Profit,
    ROUND(SUM(f.Profit) / SUM(f.Revenue) * 100, 2) AS Profit_Margin_Pct,
    COUNT(*) AS Total_Orders,
    ROUND(SUM(f.Revenue) / (SELECT SUM(Revenue) FROM Fact_Sales) * 100, 2) AS Revenue_Share_Pct
FROM Fact_Sales f
JOIN Dim_Product p ON f.Product_Key = p.Product_Key
GROUP BY p.Category
ORDER BY SUM(f.Revenue) DESC;

-- ─────────────────────────────────────────────
-- 5. Revenue by Region
-- ─────────────────────────────────────────────
SELECT 
    r.Region,
    FORMAT(SUM(f.Revenue), 2) AS Region_Revenue,
    FORMAT(SUM(f.Profit), 2) AS Region_Profit,
    ROUND(SUM(f.Profit) / SUM(f.Revenue) * 100, 2) AS Profit_Margin_Pct,
    COUNT(DISTINCT f.Order_ID) AS Total_Orders,
    COUNT(DISTINCT f.Customer_Key) AS Unique_Customers,
    ROUND(SUM(f.Revenue) / (SELECT SUM(Revenue) FROM Fact_Sales) * 100, 2) AS Revenue_Share_Pct
FROM Fact_Sales f
JOIN Dim_Region r ON f.Region_Key = r.Region_Key
GROUP BY r.Region
ORDER BY SUM(f.Revenue) DESC;

-- ─────────────────────────────────────────────
-- 6. Revenue by Quarter
-- ─────────────────────────────────────────────
SELECT 
    d.Year,
    d.Quarter_Name,
    FORMAT(SUM(f.Revenue), 2) AS Quarterly_Revenue,
    FORMAT(SUM(f.Profit), 2) AS Quarterly_Profit,
    COUNT(DISTINCT f.Order_ID) AS Total_Orders
FROM Fact_Sales f
JOIN Dim_Date d ON f.Order_Date_Key = d.Date_Key
GROUP BY d.Year, d.Quarter, d.Quarter_Name
ORDER BY d.Year, d.Quarter;

-- ─────────────────────────────────────────────
-- 7. Revenue by Payment Mode
-- ─────────────────────────────────────────────
SELECT 
    f.Payment_Mode,
    FORMAT(SUM(f.Revenue), 2) AS Revenue,
    COUNT(*) AS Transaction_Count,
    ROUND(SUM(f.Revenue) / (SELECT SUM(Revenue) FROM Fact_Sales) * 100, 2) AS Revenue_Share_Pct
FROM Fact_Sales f
GROUP BY f.Payment_Mode
ORDER BY SUM(f.Revenue) DESC;

-- ─────────────────────────────────────────────
-- 8. Revenue by Sub-Category
-- ─────────────────────────────────────────────
SELECT 
    p.Category,
    p.Sub_Category,
    FORMAT(SUM(f.Revenue), 2) AS Revenue,
    FORMAT(SUM(f.Profit), 2) AS Profit,
    ROUND(SUM(f.Profit) / SUM(f.Revenue) * 100, 2) AS Profit_Margin_Pct
FROM Fact_Sales f
JOIN Dim_Product p ON f.Product_Key = p.Product_Key
GROUP BY p.Category, p.Sub_Category
ORDER BY SUM(f.Revenue) DESC;

-- ─────────────────────────────────────────────
-- 9. Average Order Value by Category
-- ─────────────────────────────────────────────
SELECT 
    p.Category,
    FORMAT(AVG(f.Revenue), 2) AS Avg_Order_Value,
    FORMAT(MAX(f.Revenue), 2) AS Max_Order_Value,
    FORMAT(MIN(f.Revenue), 2) AS Min_Order_Value
FROM Fact_Sales f
JOIN Dim_Product p ON f.Product_Key = p.Product_Key
GROUP BY p.Category
ORDER BY AVG(f.Revenue) DESC;

-- ─────────────────────────────────────────────
-- 10. Revenue by Sales Representative
-- ─────────────────────────────────────────────
SELECT 
    sr.Sales_Representative,
    FORMAT(SUM(f.Revenue), 2) AS Total_Revenue,
    FORMAT(SUM(f.Profit), 2) AS Total_Profit,
    COUNT(DISTINCT f.Order_ID) AS Orders_Handled,
    COUNT(DISTINCT f.Customer_Key) AS Customers_Served,
    FORMAT(AVG(f.Revenue), 2) AS Avg_Order_Value
FROM Fact_Sales f
JOIN Dim_SalesRep sr ON f.SalesRep_Key = sr.SalesRep_Key
GROUP BY sr.Sales_Representative
ORDER BY SUM(f.Revenue) DESC;
