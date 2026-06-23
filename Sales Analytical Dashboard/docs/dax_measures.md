# DAX Measures

## Overview
All DAX measures for the Sales Analytical Dashboard. These measures should be created in Power BI Desktop under the Fact_Sales table (or a dedicated Measures table).

---

## Core Revenue Measures

### Total Revenue
```dax
Total Revenue = SUM(Fact_Sales[Revenue])
```
**Explanation:** Sums all revenue values across the filtered context. This is the primary top-line metric.

### Total Cost
```dax
Total Cost = SUM(Fact_Sales[Cost])
```
**Explanation:** Sums all cost values. Used to calculate profit and margins.

### Total Profit
```dax
Total Profit = SUM(Fact_Sales[Profit])
```
**Explanation:** Sums all profit values (Revenue - Cost for each transaction).

### Profit Margin %
```dax
Profit Margin % = 
DIVIDE(
    [Total Profit],
    [Total Revenue],
    0
) * 100
```
**Explanation:** Calculates profit as a percentage of revenue. Uses DIVIDE for safe division (returns 0 if revenue is zero). Multiplied by 100 for percentage display.

---

## Order Measures

### Total Orders
```dax
Total Orders = DISTINCTCOUNT(Fact_Sales[Order_ID])
```
**Explanation:** Counts unique order IDs. One order may have multiple line items, so DISTINCTCOUNT ensures accurate order counting.

### Average Order Value
```dax
Average Order Value = 
DIVIDE(
    [Total Revenue],
    [Total Orders],
    0
)
```
**Explanation:** Revenue per order. Key metric for understanding purchasing behavior and basket size.

### Total Quantity Sold
```dax
Total Quantity Sold = SUM(Fact_Sales[Quantity])
```
**Explanation:** Total units sold across all products and orders.

---

## Customer Measures

### Total Customers
```dax
Total Customers = DISTINCTCOUNT(Fact_Sales[Customer_Key])
```
**Explanation:** Counts unique customers who made purchases in the filtered period.

### Customer Retention Rate
```dax
Customer Retention Rate = 
VAR CurrentYearCustomers = 
    DISTINCT(Fact_Sales[Customer_Key])
VAR PreviousYearCustomers = 
    CALCULATETABLE(
        DISTINCT(Fact_Sales[Customer_Key]),
        DATEADD(Dim_Date[Full_Date], -1, YEAR)
    )
VAR RetainedCustomers = 
    INTERSECT(CurrentYearCustomers, PreviousYearCustomers)
RETURN
DIVIDE(
    COUNTROWS(RetainedCustomers),
    COUNTROWS(PreviousYearCustomers),
    0
) * 100
```
**Explanation:** Calculates the percentage of previous year's customers who returned this year. Uses INTERSECT to find customers present in both periods. Critical for measuring customer loyalty.

### New Customers
```dax
New Customers = 
VAR CurrentPeriodCustomers = VALUES(Fact_Sales[Customer_Key])
VAR PreviousCustomers = 
    CALCULATETABLE(
        VALUES(Fact_Sales[Customer_Key]),
        DATEADD(Dim_Date[Full_Date], -1, YEAR)
    )
RETURN
COUNTROWS(EXCEPT(CurrentPeriodCustomers, PreviousCustomers))
```
**Explanation:** Counts customers who appear in the current period but NOT in the previous year. Uses EXCEPT to find the difference between the two sets.

---

## Growth Measures

### Revenue Growth % (YoY)
```dax
Revenue Growth % = 
VAR CurrentRevenue = [Total Revenue]
VAR PreviousRevenue = 
    CALCULATE(
        [Total Revenue],
        DATEADD(Dim_Date[Full_Date], -1, YEAR)
    )
RETURN
DIVIDE(
    CurrentRevenue - PreviousRevenue,
    PreviousRevenue,
    0
) * 100
```
**Explanation:** Year-over-Year revenue growth percentage. DATEADD shifts the date context back by one year. Shows acceleration or deceleration of revenue.

### Profit Growth % (YoY)
```dax
Profit Growth % = 
VAR CurrentProfit = [Total Profit]
VAR PreviousProfit = 
    CALCULATE(
        [Total Profit],
        DATEADD(Dim_Date[Full_Date], -1, YEAR)
    )
RETURN
DIVIDE(
    CurrentProfit - PreviousProfit,
    PreviousProfit,
    0
) * 100
```
**Explanation:** Year-over-Year profit growth. Same logic as revenue growth but applied to profit.

### MoM Revenue Growth %
```dax
MoM Revenue Growth % = 
VAR CurrentRevenue = [Total Revenue]
VAR PreviousMonthRevenue = 
    CALCULATE(
        [Total Revenue],
        DATEADD(Dim_Date[Full_Date], -1, MONTH)
    )
RETURN
DIVIDE(
    CurrentRevenue - PreviousMonthRevenue,
    PreviousMonthRevenue,
    0
) * 100
```
**Explanation:** Month-over-Month growth for short-term trend analysis.

---

## Advanced Measures

### Top Product Revenue
```dax
Top Product Revenue = 
CALCULATE(
    [Total Revenue],
    TOPN(
        1,
        ALL(Dim_Product[Product_Name]),
        [Total Revenue]
    )
)
```
**Explanation:** Returns revenue of the highest-selling product. TOPN(1,...) selects the top product, ALL removes existing product filters to compare across all products.

### Previous Year Revenue
```dax
Previous Year Revenue = 
CALCULATE(
    [Total Revenue],
    DATEADD(Dim_Date[Full_Date], -1, YEAR)
)
```
**Explanation:** Time intelligence measure showing last year's revenue for comparison.

### YTD Revenue
```dax
YTD Revenue = 
TOTALYTD(
    [Total Revenue],
    Dim_Date[Full_Date]
)
```
**Explanation:** Year-to-Date cumulative revenue. Automatically resets at the start of each calendar year.

### Running Total Revenue
```dax
Running Total Revenue = 
CALCULATE(
    [Total Revenue],
    FILTER(
        ALL(Dim_Date),
        Dim_Date[Full_Date] <= MAX(Dim_Date[Full_Date])
    )
)
```
**Explanation:** Cumulative running total that doesn't reset. Useful for tracking overall business growth trajectory.

---

## Pareto & Classification Measures

### Cumulative Revenue %
```dax
Cumulative Revenue % = 
VAR CurrentProductRevenue = [Total Revenue]
VAR AllProductsTable = 
    ADDCOLUMNS(
        ALL(Dim_Product[Product_Name]),
        "@Revenue", [Total Revenue]
    )
VAR HigherProducts = 
    FILTER(AllProductsTable, [@Revenue] >= CurrentProductRevenue)
VAR CumulativeRevenue = SUMX(HigherProducts, [@Revenue])
VAR TotalRevenue = CALCULATE([Total Revenue], ALL(Dim_Product))
RETURN
DIVIDE(CumulativeRevenue, TotalRevenue, 0) * 100
```
**Explanation:** Calculates each product's cumulative contribution to total revenue (sorted descending). Used for Pareto (80/20) analysis.

### ABC Classification
```dax
ABC Class = 
SWITCH(
    TRUE(),
    [Cumulative Revenue %] <= 70, "A - High Value",
    [Cumulative Revenue %] <= 90, "B - Medium Value",
    "C - Low Value"
)
```
**Explanation:** Classifies products into A (top 70% revenue), B (next 20%), C (bottom 10%) based on their cumulative revenue contribution.

---

## KPI Formatting Measures

### Revenue Display
```dax
Revenue Display = 
VAR Rev = [Total Revenue]
RETURN
IF(
    Rev >= 10000000,
    FORMAT(Rev / 10000000, "0.00") & " Cr",
    IF(
        Rev >= 100000,
        FORMAT(Rev / 100000, "0.00") & " L",
        FORMAT(Rev, "₹#,##0")
    )
)
```
**Explanation:** Formats revenue in Indian notation (Crores/Lakhs) for dashboard display.

### Profit Margin Indicator
```dax
Margin Status = 
SWITCH(
    TRUE(),
    [Profit Margin %] >= 30, "🟢 Excellent",
    [Profit Margin %] >= 20, "🟡 Good",
    [Profit Margin %] >= 10, "🟠 Average",
    "🔴 Poor"
)
```
**Explanation:** RAG (Red-Amber-Green) status indicator for profit margins.

---

## How to Create Measures in Power BI

1. In Power BI Desktop, go to **Report View**
2. Select `Fact_Sales` table in the Fields pane
3. Click **New Measure** in the ribbon
4. Paste the DAX formula
5. Press Enter to create
6. Format the measure (Modeling → Format → Percentage/Currency as needed)

**Best Practice:** Create a dedicated "Measures" table:
```dax
Measures = ROW("Placeholder", 0)
```
Then create all measures within this table for better organization.
