# Resume Content & Interview Preparation

---

## Resume Project Description (ATS-Friendly)

### Option 1 — Data Analyst Focus
- **Developed an end-to-end Sales Analytical Dashboard** using Power BI, SQL, DAX, and Power Query, analyzing 12,000+ sales records across 6 product categories, 6 regions, and 500+ customers to deliver actionable revenue, profitability, and customer retention insights.
- **Designed a star schema data model** (1 fact table, 5 dimensions) and created 20+ DAX measures including YoY Growth, Profit Margin, Customer Retention Rate, and Pareto Analysis, enabling stakeholders to identify ₹19.9 Cr total revenue drivers.
- **Built interactive dashboards** with 25+ visualizations across 5 pages (Executive, Customer, Product, Regional, Advanced Analytics), featuring dynamic filters, drill-through navigation, and sales forecasting using 3-month moving averages.

### Option 2 — Business Analyst Focus
- **Architected a comprehensive BI solution** analyzing sales performance across Indian markets, generating 25+ business insights including customer segmentation (Consumer, Corporate, Home Office, Small Business), ABC product classification, and regional profitability analysis.
- **Created MySQL-compatible SQL scripts** for revenue, customer, product, and profitability analysis, plus advanced analytics (RFM segmentation, Pareto 80/20 rule, seasonal trends), processing 12,000+ transactional records.
- **Implemented data cleaning pipeline** using Power Query (M language) handling duplicates, missing values, text standardization, and date hierarchy generation, achieving 98% data quality from raw dataset.

### Option 3 — AI/Product Analyst Focus
- **Built a production-ready Sales Analytical Dashboard** with predictive analytics (sales forecasting, growth trending) and classification models (ABC analysis, RFM customer segmentation), enabling data-driven inventory planning and customer lifecycle management.
- **Engineered complete data pipeline**: raw CSV → Power Query cleaning → Star Schema modeling → DAX measures → Interactive dashboard, demonstrating end-to-end BI development lifecycle proficiency.

---

## Interview Questions & Answers

### Technical Questions (20)

**Q1: What is a Star Schema and why did you use it?**
A: A star schema is a dimensional modeling technique with a central fact table surrounded by dimension tables. I used it because: (1) it simplifies queries — analysts join only one fact table to relevant dimensions; (2) it optimizes Power BI performance — the Vertipaq engine handles star schemas efficiently; (3) it provides intuitive navigation — business users can easily filter by any dimension.

**Q2: Explain the difference between a Fact table and a Dimension table.**
A: Fact tables store measurable, quantitative data (Revenue, Profit, Quantity) at the grain of each transaction. Dimension tables store descriptive attributes (Customer Name, Product Category, Region) that provide context for analysis. Facts are typically numeric and additive; dimensions are typically textual and used for grouping/filtering.

**Q3: How did you handle data quality issues?**
A: I implemented a multi-step cleaning pipeline: (1) Removed 50 duplicate rows using DISTINCT; (2) Filled 240 missing values with appropriate defaults ("Unknown", "Unassigned"); (3) Standardized text casing using Text.Proper/Text.Trim; (4) Validated business rules (Quantity > 0, Revenue > 0); (5) Added derived columns for date hierarchy.

**Q4: What is ETL and how did you implement it?**
A: ETL stands for Extract, Transform, Load. Extract: loaded raw CSV into staging table. Transform: cleaned data, standardized formats, applied business rules. Load: populated star schema dimension and fact tables. I implemented this using SQL INSERT...SELECT and Power Query M code.

**Q5: Explain your approach to sales forecasting.**
A: I used a 3-month Simple Moving Average (SMA) for demand forecasting. It smooths short-term volatility while capturing trends. For production, I'd recommend ARIMA or Prophet models, but SMA is a good baseline that's interpretable for stakeholders.

**Q6: What is Pareto Analysis and how did you implement it?**
A: Pareto (80/20 rule) identifies that roughly 80% of revenue comes from 20% of products. I implemented it by: (1) Sorting products by revenue descending; (2) Calculating cumulative revenue percentage; (3) Classifying products above/below the 80% threshold. This helps prioritize inventory and marketing for high-impact products.

**Q7: How would you handle a dataset with 10M+ records?**
A: (1) Use incremental refresh in Power BI; (2) Implement aggregation tables for summary-level queries; (3) Partition data by date; (4) Use DirectQuery for real-time data instead of Import mode; (5) Optimize SQL indexes on join columns; (6) Consider a data warehouse solution like Azure Synapse or BigQuery.

**Q8: What is RFM Analysis?**
A: RFM segments customers by Recency (how recently they purchased), Frequency (how often), and Monetary value (how much they spend). Each customer gets a score on these three dimensions, enabling targeted marketing: Champions (high R+F+M), At-Risk (low R, high F+M), Lost (low on all three).

**Q9: Explain the difference between OLTP and OLAP.**
A: OLTP (Online Transaction Processing) handles day-to-day transactions — optimized for INSERT/UPDATE with normalized schemas (3NF). OLAP (Online Analytical Processing) handles analytical queries — optimized for aggregations with denormalized schemas (star/snowflake). My dashboard follows the OLAP pattern.

**Q10: How did you ensure dashboard performance?**
A: (1) Used star schema for efficient joins; (2) Created proper indexes on foreign keys; (3) Used measures instead of calculated columns where possible; (4) Limited visual count per page; (5) Used aggregated data for charts; (6) Minimized cross-filter cardinality.

**Q11: What is the difference between a Calculated Column and a Measure in DAX?**
A: Calculated Columns are computed row-by-row during data refresh and stored in memory — useful for fixed attributes (e.g., Profit Margin %). Measures are computed dynamically at query time based on filter context — useful for aggregations (e.g., Total Revenue). Measures are preferred for KPIs because they respond to slicers.

**Q12: How would you handle slowly changing dimensions?**
A: Type 1: Overwrite old values (for corrections). Type 2: Add new rows with effective dates (for historical tracking). Type 3: Add new columns. For this project, Type 1 suffices since customer attributes rarely change. For production, I'd implement Type 2 for customer segment changes.

**Q13: What data validation techniques did you apply?**
A: (1) Cross-field validation (Revenue = Quantity × Unit Price); (2) Range checks (Quantity > 0, Prices > 0); (3) Referential integrity (all foreign keys match dimension records); (4) Completeness checks (null counts per column); (5) Consistency checks (standardized casing).

**Q14: How do you choose between Import and DirectQuery in Power BI?**
A: Import: loads data into memory — fast queries, no real-time updates. DirectQuery: queries source directly — real-time but slower. I use Import for datasets under 1GB with daily refresh. DirectQuery for large databases or when real-time data is critical.

**Q15: Explain window functions. Give an example from your project.**
A: Window functions perform calculations across related rows without grouping. Example: `ROW_NUMBER() OVER (PARTITION BY Customer_Segment ORDER BY Revenue DESC)` ranks customers within each segment. I used them for running totals, moving averages, and Pareto cumulative percentages.

**Q16: What is data lineage and why does it matter?**
A: Data lineage tracks data from source to destination, documenting every transformation. It matters for: (1) debugging — tracing errors to their source; (2) compliance — audit trails for regulatory requirements; (3) impact analysis — understanding how source changes affect reports.

**Q17: How would you set up incremental refresh?**
A: (1) Add RangeStart/RangeEnd parameters to Power Query; (2) Filter the source query using these parameters; (3) Configure the refresh policy (e.g., store 3 years, refresh last 30 days); (4) Publish to Power BI Service; (5) The service automatically manages partition creation and refresh.

**Q18: What are surrogate keys and why use them?**
A: Surrogate keys are system-generated integers (auto-increment) used as primary keys instead of natural/business keys. Benefits: (1) consistent integer joins are faster; (2) insulates from business key changes; (3) handles SCD Type 2 where natural keys repeat; (4) smaller storage footprint.

**Q19: How do you handle data security in dashboards?**
A: (1) Row-Level Security (RLS) in Power BI — users see only their region/department data; (2) RBAC (Role-Based Access Control) — viewer vs. contributor roles; (3) Data masking for sensitive fields (PII); (4) Published to secure workspaces with defined access lists.

**Q20: What testing did you perform on your dashboard?**
A: (1) Data validation — cross-checked KPIs against SQL query results; (2) Filter testing — verified all filter combinations produce correct results; (3) Edge cases — tested with single year/region/category selections; (4) Performance — ensured sub-2-second load times; (5) Responsiveness — tested on desktop and mobile viewports.

---

### Power BI Questions (20)

**Q1: What are the components of Power BI?**
A: Power BI Desktop (report authoring), Power BI Service (cloud sharing/collaboration), Power BI Mobile (mobile viewing), Power BI Report Server (on-premises), Power BI Embedded (embed in applications), Power Query (data transformation), and DAX (analytical calculations).

**Q2: Explain the Power BI data refresh process.**
A: Scheduled Refresh: configure daily/weekly refreshes in Power BI Service. On-Demand: manual refresh. Incremental Refresh: only processes new/changed data. Streaming: real-time push datasets. For this project, a daily scheduled refresh at 6 AM IST would be appropriate.

**Q3: What is the difference between a Slicer and a Filter?**
A: Slicers are visual, interactive filter controls on the report canvas — visible to users. Filters can be applied at Visual, Page, or Report level — often hidden from users. Slicers offer better UX for common filter operations; filters provide more control over data scope.

**Q4: How do you implement drill-through in Power BI?**
A: (1) Create a detail page; (2) Add the drill-through field (e.g., Product Name) to the Drill-through section in Filters pane; (3) Add detail visuals on that page; (4) Users right-click a data point on the main page → Drill-through → Detail page. Power BI automatically adds a back button.

**Q5: What are Bookmarks and how did you use them?**
A: Bookmarks capture the current state of a page (filters, slicers, visual visibility). I used them for: (1) Toggle views (Revenue vs. Profit trend); (2) Navigation buttons between pages; (3) Resetting all filters to default state; (4) Creating a guided tour/walkthrough.

**Q6: Explain Row-Level Security (RLS).**
A: RLS restricts data access based on user roles. Steps: (1) Define roles in Desktop (Modeling → Manage Roles); (2) Create DAX filter expressions (e.g., [Region] = "South"); (3) Assign users to roles in Power BI Service. Each user sees only data matching their role's filter.

**Q7: What is a Calculated Table vs. a Physical Table?**
A: Physical Tables are imported from data sources. Calculated Tables are created using DAX expressions (e.g., `Measures = ROW("x",0)` or `Calendar = CALENDARAUTO()`). Calculated tables consume memory but are useful for date tables, reference tables, and what-if parameters.

**Q8: How do you optimize Power BI report performance?**
A: (1) Reduce model size — remove unused columns; (2) Use Star Schema; (3) Avoid bi-directional cross-filtering; (4) Use measures over calculated columns; (5) Limit visuals per page to <10; (6) Use aggregations for large datasets; (7) Optimize DAX — avoid FILTER over large tables.

**Q9: What is the difference between SUM and SUMX?**
A: SUM aggregates a single column directly. SUMX is an iterator — it evaluates an expression row-by-row then sums the results. Use SUM for simple column aggregation; SUMX when you need row-level calculations (e.g., `SUMX(Sales, Sales[Qty] * Sales[Price])`).

**Q10: Explain CALCULATE function.**
A: CALCULATE modifies filter context for a measure. Syntax: `CALCULATE(expression, filter1, filter2...)`. It can add filters, replace filters, or remove filters (using ALL/REMOVEFILTERS). It's the most powerful and commonly used DAX function.

**Q11: What is filter context vs. row context?**
A: Filter Context: determined by slicers, filters, and visual axes — defines which rows are included in aggregations. Row Context: exists within iterators (SUMX, FILTER) and calculated columns — provides access to individual row values. CALCULATE bridges these by converting row context to filter context.

**Q12: How do you create a Date Table in Power BI?**
A: Method 1: `Calendar = CALENDAR(DATE(2022,1,1), DATE(2026,12,31))` with added columns. Method 2: `Calendar = CALENDARAUTO()` for automatic range. Method 3: Import from Power Query. Always mark as Date Table via Table Tools. Add Year, Quarter, Month, Week columns.

**Q13: What are Power BI Dataflows?**
A: Dataflows are cloud-based ETL processes in Power BI Service. They run Power Query transformations in the cloud, storing results in Azure Data Lake. Benefits: reusable across multiple reports, centralized data prep, reduced load on source systems.

**Q14: How do you handle many-to-many relationships?**
A: Options: (1) Create a bridge table; (2) Use bi-directional cross-filtering (cautiously); (3) Use DAX measures with TREATAS or INTERSECT. In Power BI, you can directly create M:M relationships but should understand their impact on performance.

**Q15: What is the difference between Power Query and DAX?**
A: Power Query (M language): data transformation during load time — used for cleaning, merging, reshaping data. DAX: analytical calculations at query time — used for measures, KPIs, and calculated columns. Power Query runs once during refresh; DAX runs every time a user interacts.

**Q16: How do you implement dynamic titles in Power BI?**
A: Create a DAX measure: `Title = "Revenue for " & SELECTEDVALUE(Dim_Date[Year], "All Years")`. Then select the visual title → click fx → select the measure. The title updates dynamically based on slicer selections.

**Q17: What are Composite Models?**
A: Composite Models combine Import and DirectQuery storage modes in the same report. Different tables can use different modes — Import for dimensions (fast) and DirectQuery for large fact tables (real-time). Enables the best of both worlds.

**Q18: Explain aggregation tables in Power BI.**
A: Aggregation tables store pre-computed summaries (e.g., daily totals instead of individual transactions). Power BI automatically routes queries to aggregation tables when possible, falling back to detail tables for drill-through. This dramatically improves performance for large datasets.

**Q19: How do you create a mobile view in Power BI?**
A: In Power BI Desktop: View → Mobile Layout. Drag and resize visuals for phone screen dimensions. The mobile layout is served automatically to Power BI Mobile app users. Keep it simple — 3-4 key visuals, larger tap targets, vertical scrolling.

**Q20: What deployment pipeline features does Power BI offer?**
A: Power BI Deployment Pipelines provide Dev → Test → Production stages. Features: clone content between stages, compare changes, parameter rules for different environments (e.g., dev vs. prod database), and API-based automation for CI/CD integration.

---

### SQL Questions (20)

**Q1: What is the difference between WHERE and HAVING?**
A: WHERE filters rows before grouping (operates on individual rows). HAVING filters after GROUP BY (operates on aggregated results). Example: `WHERE Revenue > 1000` filters rows; `HAVING SUM(Revenue) > 100000` filters groups.

**Q2: Explain different types of JOINs.**
A: INNER JOIN: matching rows in both tables. LEFT JOIN: all rows from left + matching from right. RIGHT JOIN: all rows from right + matching from left. FULL OUTER JOIN: all rows from both. CROSS JOIN: cartesian product. In my project, I used INNER JOINs for fact-to-dimension relationships.

**Q3: What is a CTE and when do you use it?**
A: Common Table Expression (CTE) is a temporary named result set defined with WITH clause. Benefits: readability, recursive queries, referencing the same subquery multiple times. I used CTEs for customer retention analysis: `WITH yearly_customers AS (...)`.

**Q4: Explain the difference between RANK, DENSE_RANK, and ROW_NUMBER.**
A: For values [100, 90, 90, 80]: ROW_NUMBER: 1,2,3,4 (unique, arbitrary for ties). RANK: 1,2,2,4 (ties get same rank, next rank skipped). DENSE_RANK: 1,2,2,3 (ties get same rank, next rank not skipped). I used ROW_NUMBER for Top-N per segment queries.

**Q5: How do you optimize SQL query performance?**
A: (1) Create indexes on WHERE/JOIN columns; (2) Avoid SELECT *; (3) Use EXISTS instead of IN for subqueries; (4) Avoid functions on indexed columns in WHERE; (5) Use appropriate JOINs; (6) EXPLAIN/ANALYZE to check execution plans; (7) Partition large tables.

**Q6: What is normalization vs. denormalization?**
A: Normalization (1NF→3NF) eliminates redundancy — good for OLTP. Denormalization adds redundancy for read performance — good for OLAP/analytics. My star schema is denormalized for query performance while maintaining referential integrity.

**Q7: Explain UNION vs. UNION ALL.**
A: UNION combines results and removes duplicates (slower). UNION ALL combines results keeping all rows including duplicates (faster). Use UNION ALL when you know there are no duplicates or duplicates are acceptable.

**Q8: What are aggregate functions and which ones did you use?**
A: SUM, COUNT, AVG, MIN, MAX, COUNT(DISTINCT). I used SUM for Revenue/Profit, COUNT(DISTINCT) for unique customers/orders, AVG for average order value, MIN/MAX for date ranges. GROUP BY required for aggregations across categories.

**Q9: How do you handle NULL values in SQL?**
A: Use IS NULL / IS NOT NULL for comparisons (not = NULL). COALESCE(col, default) for replacing NULLs. IFNULL(col, default) in MySQL. NULLs propagate in arithmetic — use COALESCE to prevent. COUNT(column) excludes NULLs; COUNT(*) includes them.

**Q10: What is a subquery vs. a derived table?**
A: Subquery: query nested inside another query (WHERE, SELECT, or FROM clause). Derived table: subquery in FROM clause that acts as a temporary table. I used derived tables for customer order counts: `FROM (SELECT Customer_Key, COUNT(DISTINCT Order_ID) AS order_count FROM Fact_Sales GROUP BY Customer_Key) co`.

**Q11: Explain CASE WHEN statements.**
A: CASE provides conditional logic in SQL. I used it for ABC classification: `CASE WHEN cumulative_pct <= 70 THEN 'A' WHEN cumulative_pct <= 90 THEN 'B' ELSE 'C' END`. Two forms: Simple CASE (value comparison) and Searched CASE (condition evaluation).

**Q12: What are indexes and how do they help?**
A: Indexes are data structures that speed up data retrieval (like a book's index). B-tree indexes for equality/range queries, hash indexes for equality only. I created indexes on foreign keys (Customer_Key, Product_Key) and frequently filtered columns (Region, Category).

**Q13: How do window functions differ from aggregate functions?**
A: Aggregate functions collapse rows (GROUP BY). Window functions compute across related rows while preserving individual rows. Syntax: `SUM(Revenue) OVER (PARTITION BY Region ORDER BY Month)`. I used them for running totals, moving averages, and rankings.

**Q14: What is referential integrity?**
A: Referential integrity ensures foreign key values match existing primary key values in related tables. Enforced via FOREIGN KEY constraints. My Fact_Sales table references all 5 dimension tables — every Customer_Key in facts must exist in Dim_Customer.

**Q15: Explain SELF JOIN with an example.**
A: A table joined to itself. Example: finding customers who bought the same product: `FROM Fact_Sales f1 JOIN Fact_Sales f2 ON f1.Product_Key = f2.Product_Key AND f1.Customer_Key <> f2.Customer_Key`. I used self-joins for market basket analysis.

**Q16: What is the difference between DELETE, TRUNCATE, and DROP?**
A: DELETE: removes rows (can have WHERE, logged, slower). TRUNCATE: removes all rows (no WHERE, minimal logging, faster, resets identity). DROP: removes the entire table structure and data. DELETE and TRUNCATE keep the table; DROP eliminates it.

**Q17: How would you find the Nth highest salary (or revenue)?**
A: Method 1: `SELECT DISTINCT Revenue FROM Sales ORDER BY Revenue DESC LIMIT 1 OFFSET N-1`. Method 2: `DENSE_RANK() OVER (ORDER BY Revenue DESC) = N`. Method 3: Subquery with COUNT of distinct higher values.

**Q18: What is a stored procedure?**
A: A precompiled SQL program stored in the database. Benefits: reusability, performance (cached execution plans), security (grant EXECUTE without table access). I'd use stored procedures for recurring ETL operations like daily data loads.

**Q19: Explain ACID properties.**
A: Atomicity: all-or-nothing transactions. Consistency: data remains valid after transactions. Isolation: concurrent transactions don't interfere. Durability: committed data persists through failures. Critical for OLTP systems handling sales transactions.

**Q20: What is query execution order in SQL?**
A: FROM → WHERE → GROUP BY → HAVING → SELECT → DISTINCT → ORDER BY → LIMIT. This explains why you can't use column aliases in WHERE (SELECT hasn't executed yet) but can in ORDER BY.

---

### DAX Questions (20)

**Q1: What is filter context in DAX?**
A: Filter context is the set of active filters that determine which rows are evaluated in a DAX expression. Filters come from: slicers, visual axes, page/report filters, and the CALCULATE function. Understanding filter context is essential for writing correct DAX.

**Q2: Explain the CALCULATE function with an example.**
A: CALCULATE evaluates an expression in a modified filter context. Example: `CALCULATE([Total Revenue], Dim_Product[Category] = "Electronics")` calculates revenue only for Electronics, regardless of any Category slicer selection. It's the most important DAX function.

**Q3: What is the difference between ALL and ALLEXCEPT?**
A: ALL removes all filters from a table/column. ALLEXCEPT removes all filters EXCEPT the specified columns. Example: `CALCULATE([Revenue], ALL(Dim_Product))` ignores product filters. `CALCULATE([Revenue], ALLEXCEPT(Dim_Product, Dim_Product[Category]))` keeps category filter, removes product-level filters.

**Q4: Explain time intelligence functions.**
A: DAX provides built-in time intelligence: DATEADD (shift dates), TOTALYTD/TOTALQTD/TOTALMTD (period-to-date), SAMEPERIODLASTYEAR (previous year), PREVIOUSMONTH, PARALLELPERIOD. Requires a properly marked Date Table. I used DATEADD for YoY growth calculations.

**Q5: What is DIVIDE and why use it instead of /?**
A: DIVIDE(numerator, denominator, alternate) safely handles division by zero — returns the alternate value instead of an error. `DIVIDE(Profit, Revenue, 0)` is safer than `Profit/Revenue` which returns infinity/error when Revenue is 0.

**Q6: Explain SUMX vs SUM with a real scenario.**
A: SUM directly sums a column. SUMX iterates rows, evaluates an expression, then sums. Example: `SUM(Sales[Revenue])` sums the pre-calculated Revenue column. `SUMX(Sales, Sales[Quantity] * Sales[UnitPrice])` calculates revenue row-by-row then sums — useful when Revenue column doesn't exist.

**Q7: What are variables (VAR) in DAX?**
A: VAR stores intermediate results within a DAX expression, evaluated once and reused. Benefits: performance (computed once), readability, debugging. Example: `VAR CurrentRev = [Total Revenue] VAR PrevRev = CALCULATE([Total Revenue], DATEADD(...)) RETURN DIVIDE(CurrentRev - PrevRev, PrevRev)`.

**Q8: How does FILTER function work?**
A: FILTER returns a table that satisfies a condition. It's an iterator — evaluates the condition row by row. Example: `CALCULATE([Revenue], FILTER(ALL(Dim_Product), Dim_Product[Category] = "Electronics"))`. Use FILTER when conditions involve measures; use direct column filters otherwise.

**Q9: Explain TOPN function.**
A: TOPN returns the top N rows from a table, ordered by an expression. Example: `CALCULATE([Revenue], TOPN(10, ALL(Dim_Product[Product_Name]), [Total Revenue]))` gets revenue from top 10 products. Note: TOPN doesn't remove duplicates — use with DISTINCT if needed.

**Q10: What is the difference between CROSSFILTER and bi-directional relationships?**
A: Bi-directional cross-filtering is a permanent relationship setting. CROSSFILTER is a DAX function that temporarily changes the cross-filter direction within a specific measure. CROSSFILTER is safer because it's scoped to one calculation, avoiding unintended filter propagation.

**Q11: How do you create a dynamic measure selection?**
A: Create a disconnected parameter table: `Metrics = {"Revenue", "Profit", "Margin"}`. Then use SWITCH in a measure: `Selected Metric = SWITCH(SELECTEDVALUE(Metrics[Value]), "Revenue", [Total Revenue], "Profit", [Total Profit], "Margin", [Profit Margin %])`. Connect to a slicer.

**Q12: What is TREATAS and when do you use it?**
A: TREATAS treats a column/table as if it were a different column for filtering purposes. Useful when tables aren't directly related. Example: `CALCULATE([Revenue], TREATAS(VALUES(Budget[ProductID]), Dim_Product[Product_ID]))` applies budget product filters to sales data.

**Q13: Explain SELECTEDVALUE function.**
A: SELECTEDVALUE returns the value when a filter context has exactly one distinct value for a column; otherwise returns an alternate result. Used for dynamic titles: `"Revenue for " & SELECTEDVALUE(Dim_Date[Year], "All Years")`. Simpler alternative to HASONEVALUE + VALUES.

**Q14: How do you implement a running total?**
A: `Running Total = CALCULATE([Total Revenue], FILTER(ALL(Dim_Date), Dim_Date[Full_Date] <= MAX(Dim_Date[Full_Date])))`. This removes the date filter (ALL), then re-applies it only for dates up to the current maximum — accumulating revenue over time.

**Q15: What is ISBLANK vs. blank value in DAX?**
A: ISBLANK tests if a value is BLANK (DAX's version of NULL). BLANK() returns a blank value. DAX blanks are propagated in arithmetic. Use `IF(ISBLANK([Measure]), 0, [Measure])` or `[Measure] + 0` to replace blanks with zero.

**Q16: How does EARLIER function work?**
A: EARLIER refers to the current row context from an outer loop in nested iterators. Rarely needed in modern DAX — variables (VAR) are preferred. Example: ranking without window functions: `COUNTROWS(FILTER(ALL(Products), EARLIER(Products[Revenue]) >= Products[Revenue]))`.

**Q17: Explain ADDCOLUMNS vs SELECTCOLUMNS.**
A: ADDCOLUMNS adds new columns to a table while keeping all original columns. SELECTCOLUMNS creates a new table with only the specified columns. Use SELECTCOLUMNS when you don't need all original columns — better for performance.

**Q18: What is the difference between VALUES and DISTINCT?**
A: Both return unique values. VALUES includes the blank row generated by broken relationships. DISTINCT returns only actual data values (no blank row). Use VALUES when you want to account for referential integrity violations; DISTINCT for clean unique lists.

**Q19: How do you implement conditional formatting with DAX?**
A: Create a measure that returns a value used for formatting rules. Example: `Margin Color = IF([Profit Margin %] >= 30, "#10b981", IF([Profit Margin %] >= 20, "#f59e0b", "#f43f5e"))`. Apply via Conditional Formatting → Field Value → Select the measure.

**Q20: What are calculation groups in DAX?**
A: Calculation groups are reusable DAX calculation patterns applied across multiple measures. Example: a Time Intelligence calculation group with items (YTD, PY, YoY%) that can be applied to any base measure (Revenue, Profit, Orders) — reducing the number of measures needed from N×M to N+M.
