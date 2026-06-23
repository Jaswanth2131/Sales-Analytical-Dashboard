-- ============================================================
-- Sales Analytical Dashboard — Advanced Analytics
-- MySQL-Compatible Queries
-- ============================================================

-- 1. Year-over-Year Revenue Growth
SELECT curr.Year, curr.Revenue AS Current_Revenue, prev.Revenue AS Previous_Revenue,
    ROUND((curr.Revenue - prev.Revenue)/prev.Revenue*100,2) AS YoY_Growth_Pct
FROM (SELECT d.Year, SUM(f.Revenue) AS Revenue FROM Fact_Sales f
      JOIN Dim_Date d ON f.Order_Date_Key = d.Date_Key GROUP BY d.Year) curr
LEFT JOIN (SELECT d.Year, SUM(f.Revenue) AS Revenue FROM Fact_Sales f
           JOIN Dim_Date d ON f.Order_Date_Key = d.Date_Key GROUP BY d.Year) prev
ON curr.Year = prev.Year + 1 ORDER BY curr.Year;

-- 2. Month-over-Month Revenue Growth
SELECT curr.Year, curr.Month, curr.Month_Name, curr.Revenue,
    prev.Revenue AS Prev_Month_Revenue,
    ROUND((curr.Revenue - COALESCE(prev.Revenue,0))/COALESCE(prev.Revenue,1)*100,2) AS MoM_Growth_Pct
FROM (SELECT d.Year, d.Month, d.Month_Name, SUM(f.Revenue) AS Revenue
      FROM Fact_Sales f JOIN Dim_Date d ON f.Order_Date_Key = d.Date_Key
      GROUP BY d.Year, d.Month, d.Month_Name) curr
LEFT JOIN (SELECT d.Year, d.Month, SUM(f.Revenue) AS Revenue
           FROM Fact_Sales f JOIN Dim_Date d ON f.Order_Date_Key = d.Date_Key
           GROUP BY d.Year, d.Month) prev
ON (curr.Year = prev.Year AND curr.Month = prev.Month + 1)
   OR (curr.Year = prev.Year + 1 AND curr.Month = 1 AND prev.Month = 12)
ORDER BY curr.Year, curr.Month;

-- 3. Pareto Analysis (80/20 Rule) — Products
SELECT Product_Name, Category, Revenue, Cumulative_Revenue,
    ROUND(Cumulative_Revenue/Total_Revenue*100,2) AS Cumulative_Pct,
    CASE WHEN Cumulative_Revenue/Total_Revenue <= 0.8 THEN 'Top 80% Revenue' ELSE 'Bottom 20% Revenue' END AS Pareto_Class
FROM (
    SELECT p.Product_Name, p.Category, SUM(f.Revenue) AS Revenue,
        SUM(SUM(f.Revenue)) OVER (ORDER BY SUM(f.Revenue) DESC) AS Cumulative_Revenue,
        (SELECT SUM(Revenue) FROM Fact_Sales) AS Total_Revenue
    FROM Fact_Sales f JOIN Dim_Product p ON f.Product_Key = p.Product_Key
    GROUP BY p.Product_Name, p.Category
) pareto ORDER BY Revenue DESC;

-- 4. ABC Classification (Products)
SELECT Product_Name, Category, Revenue, Cumulative_Pct,
    CASE WHEN Cumulative_Pct <= 70 THEN 'A - High Value'
         WHEN Cumulative_Pct <= 90 THEN 'B - Medium Value'
         ELSE 'C - Low Value' END AS ABC_Class
FROM (
    SELECT p.Product_Name, p.Category, SUM(f.Revenue) AS Revenue,
        ROUND(SUM(SUM(f.Revenue)) OVER (ORDER BY SUM(f.Revenue) DESC) /
              (SELECT SUM(Revenue) FROM Fact_Sales) * 100, 2) AS Cumulative_Pct
    FROM Fact_Sales f JOIN Dim_Product p ON f.Product_Key = p.Product_Key
    GROUP BY p.Product_Name, p.Category
) abc ORDER BY Revenue DESC;

-- 5. Sales Forecasting — Moving Average (3-Month)
SELECT Year, Month, Month_Name, Revenue,
    ROUND(AVG(Revenue) OVER (ORDER BY Year, Month ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 2) AS Moving_Avg_3M,
    ROUND(AVG(Revenue) OVER (ORDER BY Year, Month ROWS BETWEEN 5 PRECEDING AND CURRENT ROW), 2) AS Moving_Avg_6M
FROM (SELECT d.Year, d.Month, d.Month_Name, SUM(f.Revenue) AS Revenue
      FROM Fact_Sales f JOIN Dim_Date d ON f.Order_Date_Key = d.Date_Key
      GROUP BY d.Year, d.Month, d.Month_Name) monthly
ORDER BY Year, Month;

-- 6. Customer Segmentation — RFM Analysis
SELECT Customer_ID, Customer_Name, Recency_Days, Frequency, Monetary,
    CASE WHEN Recency_Days <= 90 AND Frequency >= 10 AND Monetary >= 100000 THEN 'Champion'
         WHEN Recency_Days <= 180 AND Frequency >= 5 THEN 'Loyal'
         WHEN Recency_Days <= 90 THEN 'Recent'
         WHEN Frequency >= 5 THEN 'Frequent'
         WHEN Recency_Days > 365 THEN 'At Risk'
         ELSE 'Regular' END AS RFM_Segment
FROM (SELECT c.Customer_ID, c.Customer_Name,
        DATEDIFF('2026-06-15', MAX(d.Full_Date)) AS Recency_Days,
        COUNT(DISTINCT f.Order_ID) AS Frequency,
        SUM(f.Revenue) AS Monetary
      FROM Fact_Sales f
      JOIN Dim_Customer c ON f.Customer_Key = c.Customer_Key
      JOIN Dim_Date d ON f.Order_Date_Key = d.Date_Key
      GROUP BY c.Customer_ID, c.Customer_Name) rfm
ORDER BY Monetary DESC;

-- 7. Seasonal Analysis
SELECT d.Month, d.Month_Name, SUM(f.Revenue) AS Total_Revenue, AVG(f.Revenue) AS Avg_Revenue,
    COUNT(DISTINCT f.Order_ID) AS Orders,
    RANK() OVER (ORDER BY SUM(f.Revenue) DESC) AS Revenue_Rank
FROM Fact_Sales f JOIN Dim_Date d ON f.Order_Date_Key = d.Date_Key
GROUP BY d.Month, d.Month_Name ORDER BY d.Month;

-- 8. Weekend vs Weekday Performance
SELECT CASE WHEN d.Is_Weekend THEN 'Weekend' ELSE 'Weekday' END AS Day_Type,
    SUM(f.Revenue) AS Revenue, SUM(f.Profit) AS Profit, COUNT(*) AS Orders, AVG(f.Revenue) AS Avg_Order
FROM Fact_Sales f JOIN Dim_Date d ON f.Order_Date_Key = d.Date_Key
GROUP BY Day_Type;

-- 9. Running Total Revenue by Month
SELECT Year, Month, Month_Name, Monthly_Revenue,
    SUM(Monthly_Revenue) OVER (PARTITION BY Year ORDER BY Month) AS YTD_Revenue
FROM (SELECT d.Year, d.Month, d.Month_Name, SUM(f.Revenue) AS Monthly_Revenue
      FROM Fact_Sales f JOIN Dim_Date d ON f.Order_Date_Key = d.Date_Key
      GROUP BY d.Year, d.Month, d.Month_Name) m
ORDER BY Year, Month;

-- 10. Market Basket — Products Often Bought Together
SELECT p1.Product_Name AS Product_A, p2.Product_Name AS Product_B, COUNT(*) AS Co_Occurrence
FROM Fact_Sales f1
JOIN Fact_Sales f2 ON f1.Order_ID = f2.Order_ID AND f1.Product_Key < f2.Product_Key
JOIN Dim_Product p1 ON f1.Product_Key = p1.Product_Key
JOIN Dim_Product p2 ON f2.Product_Key = p2.Product_Key
GROUP BY p1.Product_Name, p2.Product_Name
HAVING COUNT(*) > 5 ORDER BY Co_Occurrence DESC LIMIT 20;
