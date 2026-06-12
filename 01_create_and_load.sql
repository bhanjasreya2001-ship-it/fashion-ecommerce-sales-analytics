/* =====================================================================
   FILE: 01_create_and_load.sql
   PROJECT: Fashion E-Commerce Analytics (Jewellery, Cosmetics, Skin Care)
   PURPOSE: Create staging table and load the raw (dirty) CSV export
   DB: MySQL 8.x / compatible with PostgreSQL with minor tweaks
   ===================================================================== */

CREATE DATABASE IF NOT EXISTS fashion_ecommerce;
USE fashion_ecommerce;

-- ---------------------------------------------------------------------
-- STAGING TABLE: everything loaded as text/varchar so the messy raw
-- data (blank cells, "NULL" strings, mixed date formats, negative
-- quantities, etc.) does NOT cause load errors. We clean it next.
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS stg_orders;

CREATE TABLE stg_orders (
    OrderID         VARCHAR(20),
    CustomerID      VARCHAR(20),
    CustomerName    VARCHAR(100),
    Email           VARCHAR(150),
    Gender          VARCHAR(20),
    Age             VARCHAR(10),
    City            VARCHAR(50),
    State           VARCHAR(50),
    SignupDate      VARCHAR(20),
    ProductID       VARCHAR(20),
    ProductCategory VARCHAR(30),
    ProductName     VARCHAR(100),
    Brand           VARCHAR(50),
    UnitPrice       VARCHAR(20),
    Quantity        VARCHAR(10),
    DiscountPercent VARCHAR(10),
    OrderDate       VARCHAR(20),
    PaymentMethod   VARCHAR(30),
    OrderStatus     VARCHAR(20),
    Rating          VARCHAR(10),
    ShippingFee     VARCHAR(10)
);

-- ---------------------------------------------------------------------
-- LOAD DATA (MySQL example - adjust path to where your CSV lives)
-- If using MySQL Workbench, you can instead use:
--   Table Data Import Wizard -> select fashion_ecommerce_raw.csv
-- ---------------------------------------------------------------------
LOAD DATA LOCAL INFILE '/path/to/fashion_ecommerce_raw.csv'
INTO TABLE stg_orders
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

-- Quick sanity check
SELECT COUNT(*) AS total_rows_loaded FROM stg_orders;
SELECT * FROM stg_orders LIMIT 10;
