# Project Documentation

## Sales Analytical Dashboard — Complete Technical Documentation

---

## 1. Project Overview

The **Sales Analytical Dashboard** is an end-to-end Business Intelligence solution that analyzes sales performance across products, customers, regions, and time periods for an Indian e-commerce/retail company. It combines data engineering (SQL, Power Query), data modeling (Star Schema), analytical measures (DAX), and interactive visualization to deliver actionable business insights.

**Tech Stack:** Python, SQL (MySQL-compatible), Power Query M, DAX, HTML/CSS/JavaScript, Chart.js, Power BI

---

## 2. Problem Statement

The business stakeholders need a unified platform to:
- Monitor real-time sales KPIs (Revenue, Profit, Margin, Orders, Customers)
- Identify top-performing and underperforming products, regions, and customer segments
- Track growth trends and seasonal patterns
- Forecast future sales for inventory planning
- Classify products using Pareto (80/20) and ABC analysis
- Measure customer retention and lifetime value
- Enable self-service analytics with interactive filters and drill-through

---

## 3. Architecture Diagram

```
┌─────────────┐    ┌──────────────┐    ┌───────────────┐
│ Data Source  │───>│  ETL Layer   │───>│  Data Model   │
│  (CSV/XLSX) │    │ Power Query  │    │ Star Schema   │
│  12,000+    │    │ SQL Scripts  │    │ Fact + 5 Dims │
│  records    │    │ Python Clean │    │               │
└─────────────┘    └──────────────┘    └───────┬───────┘
                                               │
                                               ▼
                                    ┌──────────────────┐
                                    │   DAX Measures    │
                                    │ 20+ KPIs/Metrics │
                                    └────────┬─────────┘
                                             │
                                             ▼
                            ┌────────────────────────────┐
                            │   Interactive Dashboard     │
                            │  5 Pages | 25+ Charts       │
                            │  Filters | Drill-through    │
                            │  Power BI / Web Dashboard   │
                            └────────────────────────────┘
                                             │
                                             ▼
                                  ┌─────────────────────┐
                                  │  Business Insights   │
                                  │  25+ Recommendations │
                                  └─────────────────────┘
```

---

## 4. Data Flow Diagram

```
Raw CSV (12,050 rows)
    │
    ├── Remove Duplicates (-50 rows)
    ├── Handle Missing Values (240 nulls filled)
    ├── Standardize Text (150 values fixed)
    ├── Validate Records (remove invalid)
    ├── Add Date Hierarchy (7 columns)
    ├── Add Profit Margin (1 column)
    │
    ▼
Cleaned Dataset (~12,000 rows, 26 columns)
    │
    ├── Load into Star Schema
    │   ├── Fact_Sales (transactional)
    │   ├── Dim_Customer (500 customers)
    │   ├── Dim_Product (64 products)
    │   ├── Dim_Date (1,627 dates)
    │   ├── Dim_Region (50 locations)
    │   └── Dim_SalesRep (30 reps)
    │
    ├── Apply DAX Measures (20+ measures)
    │
    └── Render Dashboard (5 pages, 25+ visualizations)
```

---

## 5. KPI Definitions

| KPI | Formula | Business Meaning |
|-----|---------|-----------------|
| Total Revenue | SUM(Revenue) | Gross sales amount in ₹ |
| Total Profit | SUM(Profit) | Net earnings after costs |
| Profit Margin % | Profit / Revenue × 100 | Operational efficiency |
| Total Orders | DISTINCTCOUNT(Order_ID) | Transaction volume |
| Total Customers | DISTINCTCOUNT(Customer_ID) | Customer base size |
| Average Order Value | Revenue / Orders | Basket size indicator |
| Revenue Growth % | (Current - Previous) / Previous × 100 | YoY growth rate |
| Customer Retention | Retained / Previous Customers × 100 | Loyalty metric |
| CLV | Total Revenue per Customer | Long-term customer value |
| Cumulative Revenue % | Running sum / Total × 100 | Pareto analysis |

---

## 6. Dashboard Pages

| Page | Key Visualizations | Purpose |
|------|-------------------|---------|
| Executive | 5 KPI cards, Revenue trend, Region bar, Category donut, Top 10 products | C-suite overview |
| Customer | Segmentation, CLV, Top customers table, Repeat analysis | Customer behavior |
| Product | Best sellers, Category radar, Profitability, Sub-category, Payment | Product performance |
| Regional | Region revenue/profit, Share polar, State breakdown, Table | Geographic analysis |
| Analytics | Forecast, YoY growth, Pareto, ABC classification, MoM growth | Advanced insights |

---

## 7. File Structure

```
Sales Analytical Dashboard/
├── data/
│   ├── sales_data.csv          # Raw dataset (12,050 records)
│   └── sales_data.xlsx         # Excel format
├── scripts/
│   └── generate_dataset.py     # Dataset generator
├── sql/
│   ├── create_tables.sql       # DDL + ETL scripts
│   ├── revenue_analysis.sql    # Revenue queries
│   ├── customer_analysis.sql   # Customer queries
│   ├── product_analysis.sql    # Product queries
│   ├── profitability_analysis.sql  # Profitability queries
│   └── advanced_analytics.sql  # Advanced analytics
├── dashboard/
│   ├── index.html              # Dashboard UI
│   ├── styles.css              # Premium dark theme
│   ├── app.js                  # Chart rendering
│   └── data-processor.js       # Data processing
├── docs/
│   ├── power_query_steps.md    # Power Query M code
│   ├── data_model.md           # Star schema + ERD
│   ├── dax_measures.md         # All DAX measures
│   ├── business_insights.md    # 25 insights + recommendations
│   ├── project_documentation.md # This file
│   └── resume_and_interview.md # Resume + 80 Q&As
└── README.md                   # Project overview
```
