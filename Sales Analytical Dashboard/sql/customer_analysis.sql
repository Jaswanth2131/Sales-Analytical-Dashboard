-- ============================================================
-- Sales Analytical Dashboard — Customer Analysis
-- MySQL-Compatible Queries
-- ============================================================

-- 1. Top 10 Customers by Revenue
SELECT c.Customer_ID, c.Customer_Name, c.Customer_Segment,
    SUM(f.Revenue) AS Total_Revenue, SUM(f.Profit) AS Total_Profit,
    COUNT(DISTINCT f.Order_ID) AS Total_Orders, AVG(f.Revenue) AS Avg_Order_Value
FROM Fact_Sales f JOIN Dim_Customer c ON f.Customer_Key = c.Customer_Key
GROUP BY c.Customer_ID, c.Customer_Name, c.Customer_Segment
ORDER BY Total_Revenue DESC LIMIT 10;

-- 2. Customer Lifetime Value (CLV)
SELECT c.Customer_ID, c.Customer_Name, c.Customer_Segment,
    SUM(f.Revenue) AS Lifetime_Revenue, SUM(f.Profit) AS Lifetime_Profit,
    COUNT(DISTINCT f.Order_ID) AS Total_Orders,
    DATEDIFF(MAX(d.Full_Date), MIN(d.Full_Date)) AS Tenure_Days,
    SUM(f.Revenue) / GREATEST(DATEDIFF(MAX(d.Full_Date), MIN(d.Full_Date))/365, 1) AS Annual_Value
FROM Fact_Sales f
JOIN Dim_Customer c ON f.Customer_Key = c.Customer_Key
JOIN Dim_Date d ON f.Order_Date_Key = d.Date_Key
GROUP BY c.Customer_ID, c.Customer_Name, c.Customer_Segment
ORDER BY Lifetime_Revenue DESC;

-- 3. Repeat Customers Analysis
SELECT CASE 
    WHEN order_count = 1 THEN 'One-Time' WHEN order_count BETWEEN 2 AND 5 THEN 'Occasional (2-5)'
    WHEN order_count BETWEEN 6 AND 15 THEN 'Regular (6-15)' WHEN order_count BETWEEN 16 AND 30 THEN 'Frequent (16-30)'
    ELSE 'VIP (30+)' END AS Customer_Type,
    COUNT(*) AS Customer_Count, SUM(total_revenue) AS Total_Revenue, AVG(total_revenue) AS Avg_Revenue
FROM (SELECT Customer_Key, COUNT(DISTINCT Order_ID) AS order_count, SUM(Revenue) AS total_revenue
      FROM Fact_Sales GROUP BY Customer_Key) co
GROUP BY Customer_Type ORDER BY MIN(order_count);

-- 4. Customer Segmentation Revenue
SELECT c.Customer_Segment, COUNT(DISTINCT c.Customer_Key) AS Customers,
    SUM(f.Revenue) AS Revenue, SUM(f.Profit) AS Profit, AVG(f.Revenue) AS Avg_Order_Value,
    COUNT(DISTINCT f.Order_ID) AS Orders,
    ROUND(SUM(f.Revenue)/(SELECT SUM(Revenue) FROM Fact_Sales)*100,2) AS Revenue_Share_Pct
FROM Fact_Sales f JOIN Dim_Customer c ON f.Customer_Key = c.Customer_Key
GROUP BY c.Customer_Segment ORDER BY Revenue DESC;

-- 5. New vs Returning Customers by Year
SELECT d.Year,
    COUNT(DISTINCT CASE WHEN fp.first_year = d.Year THEN f.Customer_Key END) AS New_Customers,
    COUNT(DISTINCT CASE WHEN fp.first_year < d.Year THEN f.Customer_Key END) AS Returning_Customers
FROM Fact_Sales f JOIN Dim_Date d ON f.Order_Date_Key = d.Date_Key
JOIN (SELECT Customer_Key, MIN(d2.Year) AS first_year FROM Fact_Sales f2 JOIN Dim_Date d2 ON f2.Order_Date_Key = d2.Date_Key GROUP BY Customer_Key) fp ON f.Customer_Key = fp.Customer_Key
GROUP BY d.Year ORDER BY d.Year;

-- 6. Customer Retention Rate (YoY)
WITH yc AS (SELECT DISTINCT d.Year, f.Customer_Key FROM Fact_Sales f JOIN Dim_Date d ON f.Order_Date_Key = d.Date_Key)
SELECT c.Year, COUNT(DISTINCT c.Customer_Key) AS Total, COUNT(DISTINCT p.Customer_Key) AS Retained,
    ROUND(COUNT(DISTINCT p.Customer_Key)/COUNT(DISTINCT c.Customer_Key)*100,2) AS Retention_Pct
FROM yc c LEFT JOIN yc p ON c.Customer_Key = p.Customer_Key AND p.Year = c.Year - 1
GROUP BY c.Year ORDER BY c.Year;

-- 7. Top 5 Customers per Segment
SELECT ranked.* FROM (
    SELECT c.Customer_Segment, c.Customer_Name, SUM(f.Revenue) AS Revenue,
        ROW_NUMBER() OVER (PARTITION BY c.Customer_Segment ORDER BY SUM(f.Revenue) DESC) AS rn
    FROM Fact_Sales f JOIN Dim_Customer c ON f.Customer_Key = c.Customer_Key
    GROUP BY c.Customer_Segment, c.Customer_Name) ranked
WHERE rn <= 5 ORDER BY Customer_Segment, rn;

-- 8. Customer Revenue Percentile
SELECT CASE WHEN rk <= tc*0.1 THEN 'Top 10%' WHEN rk <= tc*0.25 THEN 'Top 25%'
    WHEN rk <= tc*0.5 THEN 'Top 50%' ELSE 'Bottom 50%' END AS Tier,
    COUNT(*) AS Customers, SUM(rev) AS Revenue,
    ROUND(SUM(rev)/(SELECT SUM(Revenue) FROM Fact_Sales)*100,2) AS Share_Pct
FROM (SELECT Customer_Key, SUM(Revenue) AS rev, ROW_NUMBER() OVER (ORDER BY SUM(Revenue) DESC) AS rk,
      (SELECT COUNT(DISTINCT Customer_Key) FROM Fact_Sales) AS tc FROM Fact_Sales GROUP BY Customer_Key) r
GROUP BY Tier ORDER BY MIN(rk);
