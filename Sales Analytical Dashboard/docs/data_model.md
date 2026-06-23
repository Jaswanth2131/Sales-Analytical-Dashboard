# Data Model — Star Schema

## Overview

The Sales Analytical Dashboard uses a **Star Schema** data model, which is the industry standard for dimensional modeling in business intelligence. This design optimizes query performance, simplifies reporting, and enables intuitive slice-and-dice analysis.

---

## Entity Relationship Diagram

```mermaid
erDiagram
    Fact_Sales ||--o{ Dim_Date : "Order_Date_Key"
    Fact_Sales ||--o{ Dim_Customer : "Customer_Key"
    Fact_Sales ||--o{ Dim_Product : "Product_Key"
    Fact_Sales ||--o{ Dim_Region : "Region_Key"
    Fact_Sales ||--o{ Dim_SalesRep : "SalesRep_Key"

    Fact_Sales {
        int Sales_Key PK
        varchar Order_ID
        int Order_Date_Key FK
        int Customer_Key FK
        int Product_Key FK
        int Region_Key FK
        int SalesRep_Key FK
        int Quantity
        decimal Unit_Price
        decimal Revenue
        decimal Cost
        decimal Profit
        varchar Payment_Mode
    }

    Dim_Date {
        int Date_Key PK
        date Full_Date
        int Year
        int Quarter
        varchar Quarter_Name
        int Month
        varchar Month_Name
        int Week_Number
        int Day_Of_Week
        varchar Day_Name
        boolean Is_Weekend
        int Fiscal_Year
        int Fiscal_Quarter
    }

    Dim_Customer {
        int Customer_Key PK
        varchar Customer_ID
        varchar Customer_Name
        varchar Customer_Segment
    }

    Dim_Product {
        int Product_Key PK
        varchar Product_ID
        varchar Product_Name
        varchar Category
        varchar Sub_Category
    }

    Dim_Region {
        int Region_Key PK
        varchar Region
        varchar State
        varchar City
    }

    Dim_SalesRep {
        int SalesRep_Key PK
        varchar Sales_Representative
    }
```

---

## Table Definitions

### Fact Table: `Fact_Sales`

The central fact table containing all transactional sales data. Each row represents one line item in a sales order.

| Column | Type | Description |
|--------|------|-------------|
| Sales_Key | INT (PK) | Surrogate primary key |
| Order_ID | VARCHAR(15) | Business key for the order |
| Order_Date_Key | INT (FK) | Links to Dim_Date |
| Customer_Key | INT (FK) | Links to Dim_Customer |
| Product_Key | INT (FK) | Links to Dim_Product |
| Region_Key | INT (FK) | Links to Dim_Region |
| SalesRep_Key | INT (FK) | Links to Dim_SalesRep |
| Quantity | INT | Number of units sold |
| Unit_Price | DECIMAL(12,2) | Price per unit (₹) |
| Revenue | DECIMAL(12,2) | Total revenue (Quantity × Unit Price) |
| Cost | DECIMAL(12,2) | Total cost |
| Profit | DECIMAL(12,2) | Revenue - Cost |
| Payment_Mode | VARCHAR(50) | Payment method used |

**Grain:** One row per product per order transaction.

**Measures:** Quantity, Unit_Price, Revenue, Cost, Profit (additive facts).

---

### Dimension: `Dim_Customer`

| Column | Type | Description |
|--------|------|-------------|
| Customer_Key | INT (PK) | Surrogate key |
| Customer_ID | VARCHAR(10) | Business key (CUST-0001) |
| Customer_Name | VARCHAR(100) | Full name |
| Customer_Segment | VARCHAR(50) | Consumer / Corporate / Home Office / Small Business |

**Cardinality:** ~500 unique customers

---

### Dimension: `Dim_Product`

| Column | Type | Description |
|--------|------|-------------|
| Product_Key | INT (PK) | Surrogate key |
| Product_ID | VARCHAR(10) | Business key (PROD-0001) |
| Product_Name | VARCHAR(100) | Product name |
| Category | VARCHAR(50) | Main category (6 categories) |
| Sub_Category | VARCHAR(50) | Sub-category (~20 sub-categories) |

**Cardinality:** ~64 unique products

---

### Dimension: `Dim_Date`

| Column | Type | Description |
|--------|------|-------------|
| Date_Key | INT (PK) | YYYYMMDD format (e.g., 20240115) |
| Full_Date | DATE | Actual date value |
| Year | INT | Calendar year |
| Quarter | INT | Quarter number (1-4) |
| Quarter_Name | VARCHAR(5) | Q1, Q2, Q3, Q4 |
| Month | INT | Month number (1-12) |
| Month_Name | VARCHAR(15) | January, February, etc. |
| Week_Number | INT | ISO week number |
| Day_Of_Week | INT | 1=Sunday through 7=Saturday |
| Day_Name | VARCHAR(10) | Monday, Tuesday, etc. |
| Is_Weekend | BOOLEAN | TRUE for Saturday/Sunday |
| Fiscal_Year | INT | Indian fiscal year (Apr-Mar) |
| Fiscal_Quarter | INT | Fiscal quarter (1-4) |

**Cardinality:** ~1,627 unique dates (Jan 2022 – Jun 2026)

---

### Dimension: `Dim_Region`

| Column | Type | Description |
|--------|------|-------------|
| Region_Key | INT (PK) | Surrogate key |
| Region | VARCHAR(50) | North / South / East / West / Central / Northeast |
| State | VARCHAR(50) | Indian state name |
| City | VARCHAR(50) | City name |

**Cardinality:** ~50 unique region-state-city combinations

---

### Dimension: `Dim_SalesRep`

| Column | Type | Description |
|--------|------|-------------|
| SalesRep_Key | INT (PK) | Surrogate key |
| Sales_Representative | VARCHAR(100) | Sales rep full name |

**Cardinality:** 30 unique sales representatives

---

## Relationships

| Relationship | Type | From → To | Cardinality | Cross-Filter |
|-------------|------|-----------|-------------|-------------|
| Sales ↔ Date | Active | Fact_Sales.Order_Date_Key → Dim_Date.Date_Key | Many-to-One | Single |
| Sales ↔ Customer | Active | Fact_Sales.Customer_Key → Dim_Customer.Customer_Key | Many-to-One | Single |
| Sales ↔ Product | Active | Fact_Sales.Product_Key → Dim_Product.Product_Key | Many-to-One | Single |
| Sales ↔ Region | Active | Fact_Sales.Region_Key → Dim_Region.Region_Key | Many-to-One | Single |
| Sales ↔ SalesRep | Active | Fact_Sales.SalesRep_Key → Dim_SalesRep.SalesRep_Key | Many-to-One | Single |

All relationships follow the **Many-to-One** pattern (many fact rows to one dimension row), which is the standard for star schema design.

---

## Power BI Model Setup

In Power BI Desktop:
1. Go to **Model View** (left sidebar)
2. Drag foreign key columns from Fact_Sales to primary keys in dimension tables
3. Set all relationships to **Single** cross-filter direction
4. Mark Dim_Date as a **Date Table** (Table Tools → Mark as Date Table)
5. Set `Full_Date` as the date column

---

## Design Decisions

1. **Surrogate Keys**: Used instead of natural/business keys for better join performance
2. **Conformed Dimensions**: Each dimension is independent, enabling reuse across multiple fact tables
3. **Date Dimension**: Includes both calendar and Indian fiscal year attributes for flexible time analysis
4. **Region Hierarchy**: Region → State → City enables drill-down analysis
5. **Product Hierarchy**: Category → Sub-Category → Product Name enables product drill-down
6. **Payment Mode in Fact**: Kept as a degenerate dimension since it has low cardinality and is transaction-specific
