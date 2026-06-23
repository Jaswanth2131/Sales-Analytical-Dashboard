# 📊 Sales Analytical Dashboard

A comprehensive, industry-level **Business Intelligence** solution analyzing sales performance across products, customers, regions, and time periods. Built with **Power BI, SQL, Power Query, DAX**, and an interactive web dashboard.

---

## 🎯 Project Overview

| Metric | Value |
|--------|-------|
| **Records** | 12,000+ sales transactions |
| **Date Range** | January 2022 — June 2026 |
| **Products** | 64 across 6 categories |
| **Customers** | 500+ across 4 segments |
| **Regions** | 6 Indian regions, 20+ states |
| **Dashboard Pages** | 5 interactive pages |
| **SQL Queries** | 40+ analytical queries |
| **DAX Measures** | 20+ business measures |
| **Business Insights** | 25+ actionable findings |

---

## 🏗️ Architecture

```
Raw Data (CSV/Excel) → Power Query (Cleaning) → Star Schema (Modeling)
    → DAX Measures (Analytics) → Interactive Dashboard (Visualization)
        → Business Insights (Recommendations)
```

---

## 📁 Project Structure

```
Sales Analytical Dashboard/
├── 📂 data/                        # Dataset files
│   ├── sales_data.csv              # Raw CSV (12,050 records)
│   └── sales_data.xlsx             # Excel format
├── 📂 scripts/                     # Python scripts
│   └── generate_dataset.py         # Dataset generator
├── 📂 sql/                         # SQL analysis scripts
│   ├── create_tables.sql           # Star schema DDL + ETL
│   ├── revenue_analysis.sql        # Revenue queries (10)
│   ├── customer_analysis.sql       # Customer queries (8)
│   ├── product_analysis.sql        # Product queries (8)
│   ├── profitability_analysis.sql  # Profitability queries (10)
│   └── advanced_analytics.sql      # Advanced analytics (10)
├── 📂 dashboard/                   # Interactive web dashboard
│   ├── index.html                  # Dashboard UI (5 pages)
│   ├── styles.css                  # Premium dark theme
│   ├── app.js                      # Chart rendering (25+ charts)
│   └── data-processor.js           # Data processing engine
├── 📂 docs/                        # Documentation
│   ├── power_query_steps.md        # Power Query M code
│   ├── data_model.md               # Star schema + ERD
│   ├── dax_measures.md             # All DAX measures
│   ├── business_insights.md        # 25 insights + recommendations
│   ├── project_documentation.md    # Technical documentation
│   └── resume_and_interview.md     # Resume + 80 Q&As
└── README.md                       # This file
```

---

## 🚀 Getting Started

### Prerequisites
- Python 3.8+ (for dataset generation)
- A modern web browser (Chrome/Edge/Firefox)
- MySQL or any SQL client (for SQL scripts)
- Power BI Desktop (optional, for .pbix recreation)

### 1. Generate Dataset
```bash
pip install pandas openpyxl
python scripts/generate_dataset.py
```

### 2. Launch Dashboard
```bash
cd dashboard
# Option A: Python HTTP server
python -m http.server 8000

# Option B: Open directly in browser
# Open index.html in your browser
```
Then open `http://localhost:8000` in your browser.

### 3. Run SQL Scripts
Import `data/sales_data.csv` into your SQL database, then run scripts from the `sql/` folder.

---

## 📊 Dashboard Pages

| Page | Key Visualizations |
|------|-------------------|
| **Executive** | KPI cards, Revenue trend, Region bar chart, Category donut, Top 10 products |
| **Customer** | Segmentation donut, CLV bar, Top customers table, Repeat analysis pie |
| **Product** | Best sellers, Category radar, Profitability bars, Sub-category, Payment modes |
| **Regional** | Region revenue/profit bars, Share polar area, State breakdown, Performance table |
| **Analytics** | Sales forecast, YoY growth, Pareto chart, ABC classification, MoM growth |

### Features
- 🎛️ Dynamic filters (Year, Region, Category, Segment)
- 📱 Responsive mobile layout
- 🌙 Premium dark theme with glassmorphism
- 📈 25+ interactive Chart.js visualizations
- 🔄 Real-time filter updates across all charts

---

## 🛠️ Technology Stack

| Component | Technology |
|-----------|-----------|
| Data Generation | Python, Pandas, NumPy |
| Data Cleaning | Power Query (M Language) |
| Database | MySQL-compatible SQL |
| Data Modeling | Star Schema (1 Fact + 5 Dimensions) |
| Measures | DAX (Data Analysis Expressions) |
| Visualization | Chart.js, HTML5, CSS3, JavaScript |
| Styling | Vanilla CSS (Dark Theme, Glassmorphism) |

---

## 📈 Key Business Insights

1. **South & North regions** contribute ~50% of total revenue
2. **Electronics** is the highest revenue category but has lower margins
3. **Q4 (Oct-Dec)** drives 30-35% higher revenue (festival season)
4. **Top 10% customers** generate ~25% of total revenue (Pareto principle)
5. **UPI** is the preferred payment mode (~30% of transactions)
6. **Books & Stationery** has the highest profit margin (50%+)

See [Business Insights Report](docs/business_insights.md) for all 25 insights.

---

## 🎓 Interview Preparation

The project includes **80 interview Q&As**:
- 20 Technical Questions
- 20 Power BI Questions
- 20 SQL Questions
- 20 DAX Questions

See [Resume & Interview Prep](docs/resume_and_interview.md).

---

## 📄 License

This project is for educational and portfolio purposes.

---

**Built for Data Analyst, Business Analyst, Product Analyst, and AI Associate Engineer placement interviews (2026).**
