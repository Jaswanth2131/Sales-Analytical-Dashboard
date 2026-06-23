-- ============================================================
-- Sales Analytical Dashboard — Table Creation Script
-- MySQL-Compatible DDL
-- ============================================================

-- Drop existing tables if they exist
DROP TABLE IF EXISTS Fact_Sales;
DROP TABLE IF EXISTS Dim_Customer;
DROP TABLE IF EXISTS Dim_Product;
DROP TABLE IF EXISTS Dim_Date;
DROP TABLE IF EXISTS Dim_Region;
DROP TABLE IF EXISTS Dim_SalesRep;

-- ============================================================
-- DIMENSION TABLES
-- ============================================================

-- Dim_Customer: Customer dimension table
CREATE TABLE Dim_Customer (
    Customer_Key        INT AUTO_INCREMENT PRIMARY KEY,
    Customer_ID         VARCHAR(10) NOT NULL UNIQUE,
    Customer_Name       VARCHAR(100) NOT NULL,
    Customer_Segment    VARCHAR(50) NOT NULL,
    INDEX idx_customer_id (Customer_ID),
    INDEX idx_segment (Customer_Segment)
);

-- Dim_Product: Product dimension table
CREATE TABLE Dim_Product (
    Product_Key     INT AUTO_INCREMENT PRIMARY KEY,
    Product_ID      VARCHAR(10) NOT NULL UNIQUE,
    Product_Name    VARCHAR(100) NOT NULL,
    Category        VARCHAR(50) NOT NULL,
    Sub_Category    VARCHAR(50) NOT NULL,
    INDEX idx_product_id (Product_ID),
    INDEX idx_category (Category),
    INDEX idx_sub_category (Sub_Category)
);

-- Dim_Date: Date dimension table
CREATE TABLE Dim_Date (
    Date_Key        INT PRIMARY KEY,          -- YYYYMMDD format
    Full_Date       DATE NOT NULL UNIQUE,
    Year            INT NOT NULL,
    Quarter         INT NOT NULL,
    Quarter_Name    VARCHAR(5) NOT NULL,      -- Q1, Q2, Q3, Q4
    Month           INT NOT NULL,
    Month_Name      VARCHAR(15) NOT NULL,
    Week_Number     INT NOT NULL,
    Day_Of_Week     INT NOT NULL,
    Day_Name        VARCHAR(10) NOT NULL,
    Is_Weekend      BOOLEAN NOT NULL,
    Fiscal_Year     INT NOT NULL,             -- April-March fiscal year
    Fiscal_Quarter  INT NOT NULL,
    INDEX idx_year (Year),
    INDEX idx_month (Month),
    INDEX idx_quarter (Quarter)
);

-- Dim_Region: Region/Geography dimension table
CREATE TABLE Dim_Region (
    Region_Key      INT AUTO_INCREMENT PRIMARY KEY,
    Region          VARCHAR(50) NOT NULL,
    State           VARCHAR(50) NOT NULL,
    City            VARCHAR(50) NOT NULL,
    UNIQUE KEY uk_region_state_city (Region, State, City),
    INDEX idx_region (Region),
    INDEX idx_state (State)
);

-- Dim_SalesRep: Sales Representative dimension table
CREATE TABLE Dim_SalesRep (
    SalesRep_Key            INT AUTO_INCREMENT PRIMARY KEY,
    Sales_Representative    VARCHAR(100) NOT NULL UNIQUE,
    INDEX idx_sales_rep (Sales_Representative)
);

-- ============================================================
-- FACT TABLE
-- ============================================================

-- Fact_Sales: Central fact table
CREATE TABLE Fact_Sales (
    Sales_Key       INT AUTO_INCREMENT PRIMARY KEY,
    Order_ID        VARCHAR(15) NOT NULL,
    Order_Date_Key  INT NOT NULL,
    Customer_Key    INT NOT NULL,
    Product_Key     INT NOT NULL,
    Region_Key      INT NOT NULL,
    SalesRep_Key    INT NOT NULL,
    Quantity        INT NOT NULL,
    Unit_Price      DECIMAL(12, 2) NOT NULL,
    Revenue         DECIMAL(12, 2) NOT NULL,
    Cost            DECIMAL(12, 2) NOT NULL,
    Profit          DECIMAL(12, 2) NOT NULL,
    Payment_Mode    VARCHAR(50) NOT NULL,
    
    -- Foreign Key Constraints
    FOREIGN KEY (Order_Date_Key) REFERENCES Dim_Date(Date_Key),
    FOREIGN KEY (Customer_Key) REFERENCES Dim_Customer(Customer_Key),
    FOREIGN KEY (Product_Key) REFERENCES Dim_Product(Product_Key),
    FOREIGN KEY (Region_Key) REFERENCES Dim_Region(Region_Key),
    FOREIGN KEY (SalesRep_Key) REFERENCES Dim_SalesRep(SalesRep_Key),
    
    -- Indexes for performance
    INDEX idx_order_id (Order_ID),
    INDEX idx_order_date (Order_Date_Key),
    INDEX idx_customer (Customer_Key),
    INDEX idx_product (Product_Key),
    INDEX idx_region (Region_Key),
    INDEX idx_payment (Payment_Mode)
);

-- ============================================================
-- STAGING TABLE (for raw data import)
-- ============================================================

CREATE TABLE Staging_Sales (
    Order_ID                VARCHAR(15),
    Order_Date              DATE,
    Customer_ID             VARCHAR(10),
    Customer_Name           VARCHAR(100),
    Product_ID              VARCHAR(10),
    Product_Name            VARCHAR(100),
    Category                VARCHAR(50),
    Sub_Category            VARCHAR(50),
    Quantity                INT,
    Unit_Price              DECIMAL(12, 2),
    Revenue                 DECIMAL(12, 2),
    Cost                    DECIMAL(12, 2),
    Profit                  DECIMAL(12, 2),
    Region                  VARCHAR(50),
    State                   VARCHAR(50),
    City                    VARCHAR(50),
    Sales_Representative    VARCHAR(100),
    Customer_Segment        VARCHAR(50),
    Payment_Mode            VARCHAR(50)
);

-- ============================================================
-- ETL: Populate Dimension Tables from Staging
-- ============================================================

-- Populate Dim_Customer
INSERT INTO Dim_Customer (Customer_ID, Customer_Name, Customer_Segment)
SELECT DISTINCT Customer_ID, Customer_Name, Customer_Segment
FROM Staging_Sales
WHERE Customer_ID IS NOT NULL;

-- Populate Dim_Product
INSERT INTO Dim_Product (Product_ID, Product_Name, Category, Sub_Category)
SELECT DISTINCT Product_ID, Product_Name, Category, Sub_Category
FROM Staging_Sales
WHERE Product_ID IS NOT NULL;

-- Populate Dim_Region
INSERT INTO Dim_Region (Region, State, City)
SELECT DISTINCT Region, State, City
FROM Staging_Sales
WHERE Region IS NOT NULL AND State IS NOT NULL AND City IS NOT NULL;

-- Populate Dim_SalesRep
INSERT INTO Dim_SalesRep (Sales_Representative)
SELECT DISTINCT Sales_Representative
FROM Staging_Sales
WHERE Sales_Representative IS NOT NULL;

-- Populate Dim_Date (generates date dimension for full range)
-- Note: In MySQL, use a stored procedure or application code.
-- Below is a simplified insert for dates found in data:
INSERT INTO Dim_Date (Date_Key, Full_Date, Year, Quarter, Quarter_Name,
                      Month, Month_Name, Week_Number, Day_Of_Week, Day_Name,
                      Is_Weekend, Fiscal_Year, Fiscal_Quarter)
SELECT DISTINCT
    CAST(DATE_FORMAT(Order_Date, '%Y%m%d') AS UNSIGNED) AS Date_Key,
    Order_Date AS Full_Date,
    YEAR(Order_Date) AS Year,
    QUARTER(Order_Date) AS Quarter,
    CONCAT('Q', QUARTER(Order_Date)) AS Quarter_Name,
    MONTH(Order_Date) AS Month,
    MONTHNAME(Order_Date) AS Month_Name,
    WEEK(Order_Date) AS Week_Number,
    DAYOFWEEK(Order_Date) AS Day_Of_Week,
    DAYNAME(Order_Date) AS Day_Name,
    IF(DAYOFWEEK(Order_Date) IN (1, 7), TRUE, FALSE) AS Is_Weekend,
    IF(MONTH(Order_Date) >= 4, YEAR(Order_Date), YEAR(Order_Date) - 1) AS Fiscal_Year,
    CASE
        WHEN MONTH(Order_Date) BETWEEN 4 AND 6 THEN 1
        WHEN MONTH(Order_Date) BETWEEN 7 AND 9 THEN 2
        WHEN MONTH(Order_Date) BETWEEN 10 AND 12 THEN 3
        ELSE 4
    END AS Fiscal_Quarter
FROM Staging_Sales
WHERE Order_Date IS NOT NULL;

-- Populate Fact_Sales
INSERT INTO Fact_Sales (Order_ID, Order_Date_Key, Customer_Key, Product_Key,
                        Region_Key, SalesRep_Key, Quantity, Unit_Price,
                        Revenue, Cost, Profit, Payment_Mode)
SELECT
    s.Order_ID,
    CAST(DATE_FORMAT(s.Order_Date, '%Y%m%d') AS UNSIGNED),
    c.Customer_Key,
    p.Product_Key,
    r.Region_Key,
    sr.SalesRep_Key,
    s.Quantity,
    s.Unit_Price,
    s.Revenue,
    s.Cost,
    s.Profit,
    s.Payment_Mode
FROM Staging_Sales s
JOIN Dim_Customer c ON s.Customer_ID = c.Customer_ID
JOIN Dim_Product p ON s.Product_ID = p.Product_ID
JOIN Dim_Region r ON s.Region = r.Region AND s.State = r.State AND s.City = r.City
JOIN Dim_SalesRep sr ON s.Sales_Representative = sr.Sales_Representative
WHERE s.Order_ID IS NOT NULL;
