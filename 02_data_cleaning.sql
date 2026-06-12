/* =====================================================================
   FILE: 02_data_cleaning.sql
   PROJECT: Fashion E-Commerce Analytics
   PURPOSE: Identify data quality issues in stg_orders and build a
            clean, analysis-ready table (clean_orders).
   ===================================================================== */

USE fashion_ecommerce;

-- ---------------------------------------------------------------------
-- STEP 1: PROFILE THE DATA - find the flaws before fixing them
-- ---------------------------------------------------------------------

-- 1.1 Count nulls / blanks / placeholder "NULL" / "N/A" per important column
SELECT
    SUM(CASE WHEN Email IS NULL OR TRIM(Email) IN ('','NULL','N/A') THEN 1 ELSE 0 END) AS blank_email,
    SUM(CASE WHEN Age   IS NULL OR TRIM(Age)   IN ('','NULL','N/A') THEN 1 ELSE 0 END) AS blank_age,
    SUM(CASE WHEN State IS NULL OR TRIM(State) IN ('','NULL','N/A') THEN 1 ELSE 0 END) AS blank_state,
    SUM(CASE WHEN DiscountPercent IS NULL OR TRIM(DiscountPercent) IN ('','NULL') THEN 1 ELSE 0 END) AS blank_discount,
    SUM(CASE WHEN Rating IS NULL OR TRIM(Rating) IN ('','NULL') THEN 1 ELSE 0 END) AS blank_rating,
    SUM(CASE WHEN ShippingFee IS NULL OR TRIM(ShippingFee) IN ('','NULL') THEN 1 ELSE 0 END) AS blank_shipping
FROM stg_orders;

-- 1.2 Find inconsistent categorical values (casing / abbreviations)
SELECT DISTINCT Gender FROM stg_orders;
SELECT DISTINCT PaymentMethod FROM stg_orders;
SELECT DISTINCT OrderStatus FROM stg_orders;

-- 1.3 Find rows with invalid quantities (zero or negative - data entry errors)
SELECT * FROM stg_orders WHERE CAST(Quantity AS SIGNED) <= 0;

-- 1.4 Find exact duplicate rows (same order captured twice)
SELECT OrderID, COUNT(*) AS cnt
FROM stg_orders
GROUP BY OrderID, CustomerID, ProductID, OrderDate
HAVING COUNT(*) > 1;

-- 1.5 Inspect mixed date formats coming from SignupDate / OrderDate
SELECT DISTINCT SignupDate FROM stg_orders LIMIT 20;
SELECT DISTINCT OrderDate FROM stg_orders LIMIT 20;


-- ---------------------------------------------------------------------
-- STEP 2: BUILD THE CLEAN TABLE
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS clean_orders;

CREATE TABLE clean_orders AS
SELECT DISTINCT  -- removes exact duplicate rows found in 1.4

    CAST(OrderID AS UNSIGNED)              AS OrderID,
    CAST(CustomerID AS UNSIGNED)           AS CustomerID,
    TRIM(CustomerName)                     AS CustomerName,

    -- Email: replace placeholder/blank/malformed values with NULL
    CASE
        WHEN Email IS NULL
             OR TRIM(Email) IN ('', 'NULL')
             OR Email NOT LIKE '%@%.%'
             OR Email LIKE '%@@%'
            THEN NULL
        ELSE LOWER(TRIM(Email))
    END                                     AS Email,

    -- Gender: standardize free-text values into 3 categories
    CASE
        WHEN UPPER(TRIM(Gender)) IN ('M','MALE')   THEN 'Male'
        WHEN UPPER(TRIM(Gender)) IN ('F','FEMALE') THEN 'Female'
        ELSE 'Other'
    END                                     AS Gender,

    -- Age: handle blanks / 'N/A', flag implausible values
    CASE
        WHEN TRIM(Age) IN ('','NULL','N/A')        THEN NULL
        WHEN CAST(Age AS UNSIGNED) BETWEEN 13 AND 90 THEN CAST(Age AS UNSIGNED)
        ELSE NULL
    END                                     AS Age,

    -- City: fix casing consistency
    CONCAT(UPPER(SUBSTRING(TRIM(City),1,1)), LOWER(SUBSTRING(TRIM(City),2))) AS City,

    -- State: replace blanks with 'Unknown'
    CASE WHEN TRIM(State) IN ('','NULL') THEN 'Unknown' ELSE TRIM(State) END AS State,

    -- SignupDate: normalize multiple incoming date formats to DATE
    COALESCE(
        STR_TO_DATE(SignupDate, '%Y-%m-%d'),
        STR_TO_DATE(SignupDate, '%d/%m/%Y'),
        STR_TO_DATE(SignupDate, '%m-%d-%Y'),
        STR_TO_DATE(SignupDate, '%d-%b-%Y')
    )                                       AS SignupDate,

    ProductID,
    TRIM(ProductCategory)                  AS ProductCategory,
    TRIM(ProductName)                      AS ProductName,
    TRIM(Brand)                            AS Brand,

    ROUND(CAST(UnitPrice AS DECIMAL(10,2)), 2) AS UnitPrice,

    -- Quantity: drop invalid (<=0) orders by forcing minimum of 1
    CASE WHEN CAST(Quantity AS SIGNED) <= 0 THEN 1 ELSE CAST(Quantity AS SIGNED) END AS Quantity,

    -- DiscountPercent: blank -> 0
    CASE WHEN TRIM(DiscountPercent) IN ('','NULL') THEN 0 ELSE CAST(DiscountPercent AS UNSIGNED) END AS DiscountPercent,

    -- OrderDate: normalize multiple formats to DATE
    COALESCE(
        STR_TO_DATE(OrderDate, '%Y-%m-%d'),
        STR_TO_DATE(OrderDate, '%d/%m/%Y'),
        STR_TO_DATE(OrderDate, '%m-%d-%Y'),
        STR_TO_DATE(OrderDate, '%d-%b-%Y')
    )                                       AS OrderDate,

    -- PaymentMethod: standardize variants
    CASE
        WHEN UPPER(TRIM(PaymentMethod)) IN ('UPI') THEN 'UPI'
        WHEN UPPER(TRIM(PaymentMethod)) IN ('COD','CASH ON DELIVERY') THEN 'Cash on Delivery'
        ELSE TRIM(PaymentMethod)
    END                                     AS PaymentMethod,

    -- OrderStatus: standardize casing
    CONCAT(UPPER(SUBSTRING(TRIM(OrderStatus),1,1)), LOWER(SUBSTRING(TRIM(OrderStatus),2))) AS OrderStatus,

    -- Rating: blank/NULL -> NULL (means "not rated", kept separate from 0)
    CASE WHEN TRIM(Rating) IN ('','NULL') THEN NULL ELSE CAST(Rating AS UNSIGNED) END AS Rating,

    -- ShippingFee: blank/NULL -> 0
    CASE WHEN TRIM(ShippingFee) IN ('','NULL') THEN 0 ELSE CAST(ShippingFee AS UNSIGNED) END AS ShippingFee

FROM stg_orders;


-- ---------------------------------------------------------------------
-- STEP 3: ADD CALCULATED COLUMNS USED LATER IN EXCEL / POWER BI
-- ---------------------------------------------------------------------
ALTER TABLE clean_orders
    ADD COLUMN GrossAmount  DECIMAL(10,2),
    ADD COLUMN NetAmount    DECIMAL(10,2);

UPDATE clean_orders
SET GrossAmount = ROUND(UnitPrice * Quantity, 2),
    NetAmount   = ROUND(UnitPrice * Quantity * (1 - DiscountPercent/100.0) + ShippingFee, 2);

-- ---------------------------------------------------------------------
-- STEP 4: FINAL VALIDATION
-- ---------------------------------------------------------------------
SELECT COUNT(*) AS final_row_count FROM clean_orders;
SELECT * FROM clean_orders LIMIT 10;

-- Export this table for Excel / Power BI:
--   SELECT * INTO OUTFILE '/path/clean_orders.csv' ... (MySQL)
--   or simply right-click table -> Export in MySQL Workbench
