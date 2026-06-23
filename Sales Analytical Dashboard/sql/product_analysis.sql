-- ============================================================
-- Sales Analytical Dashboard — Product Analysis
-- MySQL-Compatible Queries
-- ============================================================

-- 1. Top 10 Selling Products by Revenue
SELECT p.Product_ID, p.Product_Name, p.Category, p.Sub_Category,
    SUM(f.Revenue) AS Total_Revenue, SUM(f.Profit) AS Total_Profit,
    SUM(f.Quantity) AS Units_Sold, COUNT(DISTINCT f.Order_ID) AS Orders,
    ROUND(SUM(f.Profit)/SUM(f.Revenue)*100,2) AS Margin_Pct
FROM Fact_Sales f JOIN Dim_Product p ON f.Product_Key = p.Product_Key
GROUP BY p.Product_ID, p.Product_Name, p.Category, p.Sub_Category
ORDER BY Total_Revenue DESC LIMIT 10;

-- 2. Top 10 Selling Products by Quantity
SELECT p.Product_Name, p.Category, SUM(f.Quantity) AS Units_Sold,
    SUM(f.Revenue) AS Revenue, AVG(f.Unit_Price) AS Avg_Price
FROM Fact_Sales f JOIN Dim_Product p ON f.Product_Key = p.Product_Key
GROUP BY p.Product_Name, p.Category ORDER BY Units_Sold DESC LIMIT 10;

-- 3. Least Selling Products (Bottom 10)
SELECT p.Product_Name, p.Category, p.Sub_Category,
    SUM(f.Quantity) AS Units_Sold, SUM(f.Revenue) AS Revenue, SUM(f.Profit) AS Profit
FROM Fact_Sales f JOIN Dim_Product p ON f.Product_Key = p.Product_Key
GROUP BY p.Product_Name, p.Category, p.Sub_Category
ORDER BY Units_Sold ASC LIMIT 10;

-- 4. Category Performance Summary
SELECT p.Category, SUM(f.Revenue) AS Revenue, SUM(f.Profit) AS Profit,
    SUM(f.Quantity) AS Units_Sold, COUNT(DISTINCT f.Order_ID) AS Orders,
    COUNT(DISTINCT p.Product_Key) AS Product_Count,
    ROUND(SUM(f.Profit)/SUM(f.Revenue)*100,2) AS Margin_Pct,
    AVG(f.Revenue) AS Avg_Order_Value
FROM Fact_Sales f JOIN Dim_Product p ON f.Product_Key = p.Product_Key
GROUP BY p.Category ORDER BY Revenue DESC;

-- 5. Sub-Category Performance
SELECT p.Category, p.Sub_Category, SUM(f.Revenue) AS Revenue, SUM(f.Profit) AS Profit,
    SUM(f.Quantity) AS Units, ROUND(SUM(f.Profit)/SUM(f.Revenue)*100,2) AS Margin_Pct
FROM Fact_Sales f JOIN Dim_Product p ON f.Product_Key = p.Product_Key
GROUP BY p.Category, p.Sub_Category ORDER BY Revenue DESC;

-- 6. Product Profitability Matrix
SELECT p.Product_Name, p.Category, SUM(f.Revenue) AS Revenue, SUM(f.Profit) AS Profit,
    ROUND(SUM(f.Profit)/SUM(f.Revenue)*100,2) AS Margin_Pct,
    CASE WHEN SUM(f.Profit)/SUM(f.Revenue) > 0.35 THEN 'High Margin'
         WHEN SUM(f.Profit)/SUM(f.Revenue) > 0.20 THEN 'Medium Margin'
         ELSE 'Low Margin' END AS Margin_Category
FROM Fact_Sales f JOIN Dim_Product p ON f.Product_Key = p.Product_Key
GROUP BY p.Product_Name, p.Category ORDER BY Margin_Pct DESC;

-- 7. Category Revenue Trend by Year
SELECT d.Year, p.Category, SUM(f.Revenue) AS Revenue, SUM(f.Profit) AS Profit
FROM Fact_Sales f
JOIN Dim_Product p ON f.Product_Key = p.Product_Key
JOIN Dim_Date d ON f.Order_Date_Key = d.Date_Key
GROUP BY d.Year, p.Category ORDER BY d.Year, Revenue DESC;

-- 8. Products with Declining Sales (YoY)
SELECT curr.Product_Name, curr.Category, prev_rev AS Prev_Year_Revenue,
    curr_rev AS Curr_Year_Revenue,
    ROUND((curr_rev - prev_rev)/prev_rev*100,2) AS Growth_Pct
FROM (SELECT p.Product_Name, p.Category, SUM(f.Revenue) AS curr_rev
      FROM Fact_Sales f JOIN Dim_Product p ON f.Product_Key = p.Product_Key
      JOIN Dim_Date d ON f.Order_Date_Key = d.Date_Key WHERE d.Year = 2025
      GROUP BY p.Product_Name, p.Category) curr
JOIN (SELECT p.Product_Name, SUM(f.Revenue) AS prev_rev
      FROM Fact_Sales f JOIN Dim_Product p ON f.Product_Key = p.Product_Key
      JOIN Dim_Date d ON f.Order_Date_Key = d.Date_Key WHERE d.Year = 2024
      GROUP BY p.Product_Name) prev ON curr.Product_Name = prev.Product_Name
WHERE curr_rev < prev_rev ORDER BY Growth_Pct ASC;
