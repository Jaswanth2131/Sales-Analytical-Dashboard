# Power Query Data Cleaning Steps

## Overview
Complete step-by-step Power Query transformations for cleaning the raw sales dataset. These steps can be applied in Power BI's Power Query Editor (Home → Transform Data).

---

## Step 1: Import Data Source

```m
// M Code — Import CSV
let
    Source = Csv.Document(
        File.Contents("D:\AIML Projects\Sales Analytical Dashboard\data\sales_data.csv"),
        [Delimiter=",", Encoding=65001, QuoteStyle=QuoteStyle.None]
    ),
    PromotedHeaders = Table.PromoteHeaders(Source, [PromoteAllScalars=true])
in
    PromotedHeaders
```

**Steps in UI:**
1. Open Power BI Desktop → Get Data → Text/CSV
2. Browse to `sales_data.csv` → Load
3. Click "Transform Data" to open Power Query Editor

---

## Step 2: Set Correct Data Types

```m
// M Code — Change column types
let
    TypedTable = Table.TransformColumnTypes(PreviousStep, {
        {"Order ID", type text},
        {"Order Date", type date},
        {"Customer ID", type text},
        {"Customer Name", type text},
        {"Product ID", type text},
        {"Product Name", type text},
        {"Category", type text},
        {"Sub-Category", type text},
        {"Quantity", Int64.Type},
        {"Unit Price", type number},
        {"Revenue", type number},
        {"Cost", type number},
        {"Profit", type number},
        {"Region", type text},
        {"State", type text},
        {"City", type text},
        {"Sales Representative", type text},
        {"Customer Segment", type text},
        {"Payment Mode", type text}
    })
in
    TypedTable
```

**Steps in UI:**
1. Select all columns → Transform → Detect Data Type
2. Manually verify: Order Date = Date, Quantity = Whole Number, Unit Price/Revenue/Cost/Profit = Decimal Number

---

## Step 3: Remove Duplicate Rows

```m
// M Code — Remove duplicates
let
    RemovedDuplicates = Table.Distinct(PreviousStep)
in
    RemovedDuplicates
```

**Steps in UI:**
1. Select all columns (Ctrl+A)
2. Home → Remove Rows → Remove Duplicates
3. Note: This should remove ~50 duplicate rows

---

## Step 4: Handle Missing Values

```m
// M Code — Replace nulls with appropriate defaults
let
    // Replace null Customer Names with "Unknown Customer"
    FilledCustomerName = Table.ReplaceValue(PreviousStep, null, "Unknown Customer",
        Replacer.ReplaceValue, {"Customer Name"}),

    // Replace null Cities with "Unknown"
    FilledCity = Table.ReplaceValue(FilledCustomerName, null, "Unknown",
        Replacer.ReplaceValue, {"City"}),

    // Replace null Payment Modes with "Unknown"
    FilledPayment = Table.ReplaceValue(FilledCity, null, "Unknown",
        Replacer.ReplaceValue, {"Payment Mode"}),

    // Replace null Sales Representatives with "Unassigned"
    FilledSalesRep = Table.ReplaceValue(FilledPayment, null, "Unassigned",
        Replacer.ReplaceValue, {"Sales Representative"})
in
    FilledSalesRep
```

**Steps in UI:**
1. Select "Customer Name" column → Transform → Replace Values → Replace `null` with `Unknown Customer`
2. Repeat for "City" → `Unknown`, "Payment Mode" → `Unknown`, "Sales Representative" → `Unassigned`

---

## Step 5: Standardize Text Values

```m
// M Code — Proper case and trim whitespace
let
    // Trim all text columns
    TrimmedTable = Table.TransformColumns(PreviousStep, {
        {"Category", Text.Trim, type text},
        {"Region", Text.Trim, type text},
        {"Customer Name", Text.Trim, type text},
        {"Product Name", Text.Trim, type text},
        {"City", Text.Trim, type text},
        {"State", Text.Trim, type text}
    }),

    // Proper case for Category (fix UPPERCASE inconsistencies)
    ProperCategory = Table.TransformColumns(TrimmedTable, {
        {"Category", Text.Proper, type text}
    }),

    // Proper case for Region (fix lowercase inconsistencies)
    ProperRegion = Table.TransformColumns(ProperCategory, {
        {"Region", Text.Proper, type text}
    }),

    // Fix specific category mappings after Proper case
    FixedCategory = Table.ReplaceValue(ProperRegion,
        "Home & Kitchen", "Home & Kitchen",
        Replacer.ReplaceText, {"Category"}),

    // Fix "Books & Stationery" 
    FixedCategory2 = Table.ReplaceValue(FixedCategory,
        "Books & Stationery", "Books & Stationery",
        Replacer.ReplaceText, {"Category"}),

    // Fix "Sports & Fitness"
    FixedCategory3 = Table.ReplaceValue(FixedCategory2,
        "Sports & Fitness", "Sports & Fitness",
        Replacer.ReplaceText, {"Category"}),

    // Fix "Beauty & Health"
    FixedCategory4 = Table.ReplaceValue(FixedCategory3,
        "Beauty & Health", "Beauty & Health",
        Replacer.ReplaceText, {"Category"})
in
    FixedCategory4
```

**Steps in UI:**
1. Select "Category" column → Transform → Trim → Then Transform → Capitalize Each Word
2. Select "Region" column → Transform → Trim → Then Transform → Capitalize Each Word
3. Manually verify and fix any "&" cases using Replace Values

---

## Step 6: Remove Invalid Records

```m
// M Code — Filter out invalid records
let
    // Remove rows where Quantity <= 0
    ValidQuantity = Table.SelectRows(PreviousStep, each [Quantity] > 0),

    // Remove rows where Revenue <= 0
    ValidRevenue = Table.SelectRows(ValidQuantity, each [Revenue] > 0),

    // Remove rows where Unit Price <= 0
    ValidPrice = Table.SelectRows(ValidRevenue, each [Unit Price] > 0),

    // Remove rows with future dates beyond data generation date
    ValidDates = Table.SelectRows(ValidPrice, each [Order Date] <= #date(2026, 6, 15))
in
    ValidDates
```

**Steps in UI:**
1. Click filter arrow on "Quantity" → Number Filters → Greater Than → 0
2. Click filter arrow on "Revenue" → Number Filters → Greater Than → 0
3. Click filter arrow on "Order Date" → Date Filters → Before → 2026-06-16

---

## Step 7: Create Date Hierarchy Columns

```m
// M Code — Add date hierarchy columns
let
    // Year
    AddYear = Table.AddColumn(PreviousStep, "Year", each Date.Year([Order Date]), Int64.Type),

    // Quarter Number
    AddQuarter = Table.AddColumn(AddYear, "Quarter", each Date.QuarterOfYear([Order Date]), Int64.Type),

    // Quarter Name
    AddQuarterName = Table.AddColumn(AddQuarter, "Quarter Name",
        each "Q" & Text.From(Date.QuarterOfYear([Order Date])), type text),

    // Month Number
    AddMonthNum = Table.AddColumn(AddQuarterName, "Month Number", each Date.Month([Order Date]), Int64.Type),

    // Month Name
    AddMonthName = Table.AddColumn(AddMonthNum, "Month Name",
        each Date.MonthName([Order Date]), type text),

    // Week Number
    AddWeek = Table.AddColumn(AddMonthName, "Week Number",
        each Date.WeekOfYear([Order Date]), Int64.Type),

    // Day of Week
    AddDayOfWeek = Table.AddColumn(AddWeek, "Day of Week",
        each Date.DayOfWeekName([Order Date]), type text),

    // Fiscal Year (April to March)
    AddFiscalYear = Table.AddColumn(AddDayOfWeek, "Fiscal Year",
        each if Date.Month([Order Date]) >= 4
             then Date.Year([Order Date])
             else Date.Year([Order Date]) - 1, Int64.Type),

    // Fiscal Quarter
    AddFiscalQuarter = Table.AddColumn(AddFiscalYear, "Fiscal Quarter",
        each if Date.Month([Order Date]) >= 4 and Date.Month([Order Date]) <= 6 then 1
        else if Date.Month([Order Date]) >= 7 and Date.Month([Order Date]) <= 9 then 2
        else if Date.Month([Order Date]) >= 10 then 3
        else 4, Int64.Type)
in
    AddFiscalQuarter
```

**Steps in UI:**
1. Select "Order Date" → Add Column → Date → Year
2. Add Column → Date → Quarter → Quarter of Year
3. Add Custom Column: `"Q" & Text.From(Date.QuarterOfYear([Order Date]))`
4. Add Column → Date → Month → Month of Year (number)
5. Add Column → Date → Month → Name of Month
6. Add Column → Date → Week → Week of Year
7. Add Column → Date → Day → Name of Day
8. Add Custom Column for Fiscal Year (formula above)
9. Add Custom Column for Fiscal Quarter (formula above)

---

## Step 8: Add Calculated Columns

```m
// M Code — Add profit margin column
let
    AddProfitMargin = Table.AddColumn(PreviousStep, "Profit Margin %",
        each if [Revenue] <> 0 then [Profit] / [Revenue] * 100 else 0,
        type number),

    // Round to 2 decimal places
    RoundedMargin = Table.TransformColumns(AddProfitMargin,
        {{"Profit Margin %", each Number.Round(_, 2), type number}})
in
    RoundedMargin
```

---

## Step 9: Final Validation & Load

```m
// Complete M Code — Full Transformation
let
    Source = Csv.Document(File.Contents("sales_data.csv"), [Delimiter=",", Encoding=65001]),
    Headers = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    Types = Table.TransformColumnTypes(Headers, {
        {"Order ID", type text}, {"Order Date", type date}, {"Customer ID", type text},
        {"Customer Name", type text}, {"Product ID", type text}, {"Product Name", type text},
        {"Category", type text}, {"Sub-Category", type text}, {"Quantity", Int64.Type},
        {"Unit Price", type number}, {"Revenue", type number}, {"Cost", type number},
        {"Profit", type number}, {"Region", type text}, {"State", type text},
        {"City", type text}, {"Sales Representative", type text},
        {"Customer Segment", type text}, {"Payment Mode", type text}
    }),
    Deduped = Table.Distinct(Types),
    FilledNulls = Table.ReplaceValue(
        Table.ReplaceValue(
            Table.ReplaceValue(
                Table.ReplaceValue(Deduped, null, "Unknown Customer", Replacer.ReplaceValue, {"Customer Name"}),
                null, "Unknown", Replacer.ReplaceValue, {"City"}),
            null, "Unknown", Replacer.ReplaceValue, {"Payment Mode"}),
        null, "Unassigned", Replacer.ReplaceValue, {"Sales Representative"}),
    Trimmed = Table.TransformColumns(FilledNulls, {
        {"Category", Text.Trim}, {"Region", Text.Trim}, {"Customer Name", Text.Trim}
    }),
    ProperCased = Table.TransformColumns(Trimmed, {
        {"Category", Text.Proper}, {"Region", Text.Proper}
    }),
    ValidRows = Table.SelectRows(ProperCased, each [Quantity] > 0 and [Revenue] > 0 and [Order Date] <= #date(2026,6,15)),
    AddYear = Table.AddColumn(ValidRows, "Year", each Date.Year([Order Date]), Int64.Type),
    AddQuarter = Table.AddColumn(AddYear, "Quarter", each "Q" & Text.From(Date.QuarterOfYear([Order Date])), type text),
    AddMonth = Table.AddColumn(AddQuarter, "Month Name", each Date.MonthName([Order Date]), type text),
    AddMonthNum = Table.AddColumn(AddMonth, "Month Number", each Date.Month([Order Date]), Int64.Type),
    AddWeek = Table.AddColumn(AddMonthNum, "Week Number", each Date.WeekOfYear([Order Date]), Int64.Type),
    AddDay = Table.AddColumn(AddWeek, "Day of Week", each Date.DayOfWeekName([Order Date]), type text),
    AddMargin = Table.AddColumn(AddDay, "Profit Margin %",
        each if [Revenue] <> 0 then Number.Round([Profit]/[Revenue]*100, 2) else 0, type number)
in
    AddMargin
```

**Final Steps in UI:**
1. Review all transformations in Applied Steps panel
2. Click "Close & Apply" to load the cleaned data into Power BI model
3. Verify row count (should be ~11,950 after removing duplicates/invalids)

---

## Summary of Transformations

| Step | Action | Records Affected |
|------|--------|-----------------|
| 1 | Import CSV | 12,050 rows loaded |
| 2 | Set Data Types | All 19 columns typed |
| 3 | Remove Duplicates | ~50 rows removed |
| 4 | Handle Missing Values | ~240 nulls filled |
| 5 | Standardize Text | ~150 values fixed |
| 6 | Remove Invalid Records | ~0 rows (data is valid) |
| 7 | Add Date Hierarchy | 7 new columns added |
| 8 | Add Profit Margin | 1 new column added |
| 9 | Final Validation | Clean dataset ready |
