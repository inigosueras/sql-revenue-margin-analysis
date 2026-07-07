-- ============================================================
-- Project: Revenue & Margin Performance SQL Analysis
-- Script: 03_data_quality_checks.sql
-- Author: Iñigo Serrano
-- Purpose: Validate row counts, relationships and data consistency
--          before performing business analysis.
-- Database: SQLite
-- ============================================================


-- ============================================================
-- 1. Row count by table
-- ============================================================

SELECT 'regions' AS table_name, COUNT(*) AS row_count FROM regions
UNION ALL
SELECT 'customers', COUNT(*) FROM customers
UNION ALL
SELECT 'products', COUNT(*) FROM products
UNION ALL
SELECT 'sales_reps', COUNT(*) FROM sales_reps
UNION ALL
SELECT 'prices', COUNT(*) FROM prices
UNION ALL
SELECT 'sales', COUNT(*) FROM sales
UNION ALL
SELECT 'opportunities', COUNT(*) FROM opportunities;


-- ============================================================
-- 2. Check sales with missing customers
-- Expected result: 0 rows
-- ============================================================

SELECT
    s.sale_id,
    s.customer_id
FROM sales s
LEFT JOIN customers c
    ON s.customer_id = c.customer_id
WHERE c.customer_id IS NULL;


-- ============================================================
-- 3. Check sales with missing products
-- Expected result: 0 rows
-- ============================================================

SELECT
    s.sale_id,
    s.product_id
FROM sales s
LEFT JOIN products p
    ON s.product_id = p.product_id
WHERE p.product_id IS NULL;


-- ============================================================
-- 4. Check sales with missing sales reps
-- Expected result: 0 rows
-- ============================================================

SELECT
    s.sale_id,
    s.sales_rep_id
FROM sales s
LEFT JOIN sales_reps sr
    ON s.sales_rep_id = sr.sales_rep_id
WHERE sr.sales_rep_id IS NULL;


-- ============================================================
-- 5. Check customers with missing regions
-- Expected result: 0 rows
-- ============================================================

SELECT
    c.customer_id,
    c.customer_name,
    c.region_id
FROM customers c
LEFT JOIN regions r
    ON c.region_id = r.region_id
WHERE r.region_id IS NULL;


-- ============================================================
-- 6. Check sales reps with missing regions
-- Expected result: 0 rows
-- ============================================================

SELECT
    sr.sales_rep_id,
    sr.sales_rep_name,
    sr.region_id
FROM sales_reps sr
LEFT JOIN regions r
    ON sr.region_id = r.region_id
WHERE r.region_id IS NULL;


-- ============================================================
-- 7. Check opportunities with missing customers
-- Expected result: 0 rows
-- ============================================================

SELECT
    o.opportunity_id,
    o.customer_id
FROM opportunities o
LEFT JOIN customers c
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;


-- ============================================================
-- 8. Check opportunities with missing products
-- Expected result: 0 rows
-- ============================================================

SELECT
    o.opportunity_id,
    o.product_id
FROM opportunities o
LEFT JOIN products p
    ON o.product_id = p.product_id
WHERE p.product_id IS NULL;


-- ============================================================
-- 9. Check opportunities with missing sales reps
-- Expected result: 0 rows
-- ============================================================

SELECT
    o.opportunity_id,
    o.sales_rep_id
FROM opportunities o
LEFT JOIN sales_reps sr
    ON o.sales_rep_id = sr.sales_rep_id
WHERE sr.sales_rep_id IS NULL;


-- ============================================================
-- 10. Check negative or zero quantities
-- Expected result: 0 rows
-- ============================================================

SELECT *
FROM sales
WHERE quantity <= 0;


-- ============================================================
-- 11. Check invalid unit prices
-- Expected result: 0 rows
-- ============================================================

SELECT *
FROM sales
WHERE unit_price <= 0;


-- ============================================================
-- 12. Check invalid discounts
-- Expected result: 0 rows
-- ============================================================

SELECT *
FROM sales
WHERE discount_pct < 0
   OR discount_pct > 1;


-- ============================================================
-- 13. Check invalid product costs
-- Expected result: 0 rows
-- ============================================================

SELECT *
FROM products
WHERE standard_cost <= 0;


-- ============================================================
-- 14. Check invalid target margin percentages
-- Expected result: 0 rows
-- ============================================================

SELECT *
FROM products
WHERE target_margin_pct < 0
   OR target_margin_pct > 1;


-- ============================================================
-- 15. Check invalid opportunity probabilities
-- Expected result: 0 rows
-- ============================================================

SELECT *
FROM opportunities
WHERE probability_pct < 0
   OR probability_pct > 1;


-- ============================================================
-- 16. Preview enriched sales data
-- ============================================================

SELECT
    s.sale_id,
    s.sale_date,
    c.customer_name,
    c.country,
    r.region_name,
    p.product_name,
    p.category,
    sr.sales_rep_name,
    s.quantity,
    s.unit_price,
    s.discount_pct,
    ROUND(s.quantity * s.unit_price * (1 - s.discount_pct), 2) AS net_revenue
FROM sales s
LEFT JOIN customers c
    ON s.customer_id = c.customer_id
LEFT JOIN regions r
    ON c.region_id = r.region_id
LEFT JOIN products p
    ON s.product_id = p.product_id
LEFT JOIN sales_reps sr
    ON s.sales_rep_id = sr.sales_rep_id
ORDER BY s.sale_date
LIMIT 20;