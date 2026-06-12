/* =====================================================================
   FILE: 03_analysis_queries.sql
   PROJECT: Fashion E-Commerce Analytics
   PURPOSE: Business analysis queries on clean_orders, demonstrating
            SELECT, WHERE, JOINS, GROUP BY, HAVING, ORDER BY.
   ===================================================================== */

USE fashion_ecommerce;

-- ---------------------------------------------------------------------
-- Supporting dimension table: build a simple customer lookup table to
-- demonstrate JOIN usage (one row per customer)
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS dim_customers;

CREATE TABLE dim_customers AS
SELECT DISTINCT
    CustomerID, CustomerName, Email, Gender, Age, City, State, SignupDate
FROM clean_orders;

DROP TABLE IF EXISTS fact_orders;

CREATE TABLE fact_orders AS
SELECT
    OrderID, CustomerID, ProductID, ProductCategory, ProductName, Brand,
    UnitPrice, Quantity, DiscountPercent, OrderDate, PaymentMethod,
    OrderStatus, Rating, ShippingFee, GrossAmount, NetAmount
FROM clean_orders;


-- =======================================================================
-- Q1. Total revenue and order count by product category
-- (SELECT, GROUP BY, ORDER BY)
-- =======================================================================
SELECT
    ProductCategory,
    COUNT(*)                AS total_orders,
    SUM(NetAmount)           AS total_revenue,
    ROUND(AVG(NetAmount),2)  AS avg_order_value
FROM fact_orders
GROUP BY ProductCategory
ORDER BY total_revenue DESC;


-- =======================================================================
-- Q2. Top 10 best-selling products by quantity sold
-- (SELECT, WHERE, GROUP BY, ORDER BY)
-- =======================================================================
SELECT
    ProductName,
    Brand,
    ProductCategory,
    SUM(Quantity)   AS units_sold,
    SUM(NetAmount)  AS revenue
FROM fact_orders
WHERE OrderStatus <> 'Cancelled'
GROUP BY ProductName, Brand, ProductCategory
ORDER BY units_sold DESC
LIMIT 10;


-- =======================================================================
-- Q3. Customers (joined with order data) who have spent more than
-- ₹10,000 in total and placed at least 3 orders
-- (JOIN, GROUP BY, HAVING, ORDER BY)
-- =======================================================================
SELECT
    c.CustomerID,
    c.CustomerName,
    c.City,
    c.State,
    COUNT(f.OrderID)        AS total_orders,
    SUM(f.NetAmount)         AS lifetime_value
FROM dim_customers c
JOIN fact_orders f ON c.CustomerID = f.CustomerID
WHERE f.OrderStatus = 'Delivered'
GROUP BY c.CustomerID, c.CustomerName, c.City, c.State
HAVING SUM(f.NetAmount) > 10000 AND COUNT(f.OrderID) >= 3
ORDER BY lifetime_value DESC;


-- =======================================================================
-- Q4. Monthly revenue trend per category (for Excel pivot table source)
-- (SELECT, GROUP BY, ORDER BY, date functions)
-- =======================================================================
SELECT
    DATE_FORMAT(OrderDate, '%Y-%m') AS order_month,
    ProductCategory,
    SUM(NetAmount)                  AS revenue,
    COUNT(*)                        AS orders
FROM fact_orders
GROUP BY order_month, ProductCategory
ORDER BY order_month, ProductCategory;


-- =======================================================================
-- Q5. Payment method preference by city (top cities only)
-- (JOIN, WHERE, GROUP BY, HAVING, ORDER BY)
-- =======================================================================
SELECT
    c.City,
    f.PaymentMethod,
    COUNT(*) AS order_count
FROM fact_orders f
JOIN dim_customers c ON f.CustomerID = c.CustomerID
WHERE c.City IN (
        SELECT City FROM dim_customers GROUP BY City HAVING COUNT(*) > 15
      )
GROUP BY c.City, f.PaymentMethod
ORDER BY c.City, order_count DESC;


-- =======================================================================
-- Q6. Average rating per brand, only for brands with 20+ rated orders
-- (WHERE, GROUP BY, HAVING, ORDER BY)
-- =======================================================================
SELECT
    Brand,
    ProductCategory,
    COUNT(Rating)        AS rated_orders,
    ROUND(AVG(Rating),2) AS avg_rating
FROM fact_orders
WHERE Rating IS NOT NULL
GROUP BY Brand, ProductCategory
HAVING COUNT(Rating) >= 20
ORDER BY avg_rating DESC;


-- =======================================================================
-- Q7. Cancellation & return rate by category
-- (SELECT, CASE, GROUP BY, ORDER BY)
-- =======================================================================
SELECT
    ProductCategory,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN OrderStatus IN ('Cancelled','Returned') THEN 1 ELSE 0 END) AS cancelled_or_returned,
    ROUND(100.0 * SUM(CASE WHEN OrderStatus IN ('Cancelled','Returned') THEN 1 ELSE 0 END) / COUNT(*), 2) AS pct_cancel_return
FROM fact_orders
GROUP BY ProductCategory
ORDER BY pct_cancel_return DESC;


-- =======================================================================
-- Q8. Customer segmentation by age group and gender
-- (JOIN, GROUP BY, ORDER BY, CASE)
-- =======================================================================
SELECT
    CASE
        WHEN c.Age IS NULL THEN 'Unknown'
        WHEN c.Age < 25 THEN '18-24'
        WHEN c.Age < 35 THEN '25-34'
        WHEN c.Age < 45 THEN '35-44'
        ELSE '45+'
    END AS age_group,
    c.Gender,
    COUNT(DISTINCT c.CustomerID) AS customers,
    SUM(f.NetAmount) AS revenue
FROM dim_customers c
JOIN fact_orders f ON c.CustomerID = f.CustomerID
GROUP BY age_group, c.Gender
ORDER BY revenue DESC;


-- =======================================================================
-- Q9. Discount effectiveness: revenue & order count by discount bracket
-- (SELECT, CASE, GROUP BY, ORDER BY)
-- =======================================================================
SELECT
    CASE
        WHEN DiscountPercent = 0 THEN 'No Discount'
        WHEN DiscountPercent <= 10 THEN '1-10%'
        WHEN DiscountPercent <= 20 THEN '11-20%'
        ELSE '21%+'
    END AS discount_bracket,
    COUNT(*) AS orders,
    SUM(NetAmount) AS revenue,
    ROUND(AVG(Quantity),2) AS avg_qty_per_order
FROM fact_orders
GROUP BY discount_bracket
ORDER BY revenue DESC;
