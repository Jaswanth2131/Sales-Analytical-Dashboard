-- ============================================================
-- Sales Analytical Dashboard — Profitability Analysis
-- MySQL-Compatible Queries
-- ============================================================

-- 1. Overall Profitability Summary
SELECT SUM(Revenue) AS Total_Revenue, SUM(Cost) AS Total_Cost, SUM(Profit) AS Total_Profit,
    ROUND(SUM(Profit)/SUM(Revenue)*100,2) AS Profit_Margin_Pct,
    ROUND(SUM(Profit)/SUM(Cost)*100,2) AS Return_On_Cost_Pct
FROM Fact_Sales;

-- 2. Profit by Region
SELECT r.Region, SUM(f.Revenue) AS Revenue, SUM(f.Cost) AS Cost, SUM(f.Profit) AS Profit,
    ROUND(SUM(f.Profit)/SUM(f.Revenue)*100,2) AS Margin_Pct,
    COUNT(DISTINCT f.Order_ID) AS Orders
FROM Fact_Sales f JOIN Dim_Region r ON f.Region_Key = r.Region_Key
GROUP BY r.Region ORDER BY Profit DESC;

-- 3. Profit by Product
SELECT p.Product_Name, p.Category, SUM(f.Revenue) AS Revenue, SUM(f.Cost) AS Cost,
    SUM(f.Profit) AS Profit, ROUND(SUM(f.Profit)/SUM(f.Revenue)*100,2) AS Margin_Pct
FROM Fact_Sales f JOIN Dim_Product p ON f.Product_Key = p.Product_Key
GROUP BY p.Product_Name, p.Category ORDER BY Profit DESC;

-- 4. Profit by Category
SELECT p.Category, SUM(f.Revenue) AS Revenue, SUM(f.Cost) AS Cost, SUM(f.Profit) AS Profit,
    ROUND(SUM(f.Profit)/SUM(f.Revenue)*100,2) AS Margin_Pct,
    SUM(f.Quantity) AS Units_Sold
FROM Fact_Sales f JOIN Dim_Product p ON f.Product_Key = p.Product_Key
GROUP BY p.Category ORDER BY Profit DESC;

-- 5. Monthly Profit Trend
SELECT d.Year, d.Month, d.Month_Name, SUM(f.Revenue) AS Revenue, SUM(f.Profit) AS Profit,
    ROUND(SUM(f.Profit)/SUM(f.Revenue)*100,2) AS Margin_Pct
FROM Fact_Sales f JOIN Dim_Date d ON f.Order_Date_Key = d.Date_Key
GROUP BY d.Year, d.Month, d.Month_Name ORDER BY d.Year, d.Month;

-- 6. Profit by Customer Segment
SELECT c.Customer_Segment, SUM(f.Revenue) AS Revenue, SUM(f.Profit) AS Profit,
    ROUND(SUM(f.Profit)/SUM(f.Revenue)*100,2) AS Margin_Pct, COUNT(DISTINCT c.Customer_Key) AS Customers
FROM Fact_Sales f JOIN Dim_Customer c ON f.Customer_Key = c.Customer_Key
GROUP BY c.Customer_Segment ORDER BY Profit DESC;

-- 7. Profit by Payment Mode
SELECT f.Payment_Mode, SUM(f.Revenue) AS Revenue, SUM(f.Profit) AS Profit,
    ROUND(SUM(f.Profit)/SUM(f.Revenue)*100,2) AS Margin_Pct, COUNT(*) AS Transactions
FROM Fact_Sales f GROUP BY f.Payment_Mode ORDER BY Profit DESC;

-- 8. Loss-Making Orders (Negative Profit)
SELECT COUNT(*) AS Loss_Orders, SUM(Revenue) AS Revenue, SUM(Profit) AS Total_Loss,
    AVG(Profit) AS Avg_Loss_Per_Order
FROM Fact_Sales WHERE Profit < 0;

-- 9. Profit by Sales Representative
SELECT sr.Sales_Representative, SUM(f.Revenue) AS Revenue, SUM(f.Profit) AS Profit,
    ROUND(SUM(f.Profit)/SUM(f.Revenue)*100,2) AS Margin_Pct,
    COUNT(DISTINCT f.Order_ID) AS Orders
FROM Fact_Sales f JOIN Dim_SalesRep sr ON f.SalesRep_Key = sr.SalesRep_Key
GROUP BY sr.Sales_Representative ORDER BY Profit DESC;

-- 10. State-wise Profitability
SELECT r.Region, r.State, SUM(f.Revenue) AS Revenue, SUM(f.Profit) AS Profit,
    ROUND(SUM(f.Profit)/SUM(f.Revenue)*100,2) AS Margin_Pct
FROM Fact_Sales f JOIN Dim_Region r ON f.Region_Key = r.Region_Key
GROUP BY r.Region, r.State ORDER BY Profit DESC;
