-- ============================================================
-- Project: Revenue & Margin Performance SQL Analysis
-- Script: 06_pricing_analysis.sql
-- Author: Iñigo Serrano
-- Purpose: Analyze pricing performance, discounts and potential
--          margin leakage.
-- Database: SQLite
-- ============================================================


-- ============================================================
-- 1. Average discount by product
-- ============================================================

SELECT
    p.product_name,
    p.category,
    ROUND(AVG(s.discount_pct) * 100, 2) AS avg_discount_pct,
    ROUND(SUM(s.quantity * s.unit_price * s.discount_pct), 2) AS estimated_discount_value,
    ROUND(SUM(s.quantity * s.unit_price * (1 - s.discount_pct)), 2) AS net_revenue
FROM sales s
INNER JOIN products p
    ON s.product_id = p.product_id
GROUP BY
    p.product_name,
    p.category
ORDER BY avg_discount_pct DESC;


-- ============================================================
-- 2. Average discount by customer
-- ============================================================

SELECT
    c.customer_name,
    c.customer_segment,
    c.country,
    ROUND(AVG(s.discount_pct) * 100, 2) AS avg_discount_pct,
    ROUND(SUM(s.quantity * s.unit_price * s.discount_pct), 2) AS estimated_discount_value,
    ROUND(SUM(s.quantity * s.unit_price * (1 - s.discount_pct)), 2) AS net_revenue
FROM sales s
INNER JOIN customers c
    ON s.customer_id = c.customer_id
GROUP BY
    c.customer_name,
    c.customer_segment,
    c.country
ORDER BY avg_discount_pct DESC;


-- ============================================================
-- 3. Average discount by sales representative
-- ============================================================

SELECT
    sr.sales_rep_name,
    sr.team,
    ROUND(AVG(s.discount_pct) * 100, 2) AS avg_discount_pct,
    ROUND(SUM(s.quantity * s.unit_price * s.discount_pct), 2) AS estimated_discount_value,
    ROUND(SUM(s.quantity * s.unit_price * (1 - s.discount_pct)), 2) AS net_revenue
FROM sales s
INNER JOIN sales_reps sr
    ON s.sales_rep_id = sr.sales_rep_id
GROUP BY
    sr.sales_rep_name,
    sr.team
ORDER BY avg_discount_pct DESC;


-- ============================================================
-- 4. Discount bands
-- ============================================================

SELECT
    CASE
        WHEN discount_pct = 0 THEN 'No Discount'
        WHEN discount_pct > 0 AND discount_pct <= 0.05 THEN 'Low Discount'
        WHEN discount_pct > 0.05 AND discount_pct <= 0.10 THEN 'Moderate Discount'
        WHEN discount_pct > 0.10 AND discount_pct <= 0.15 THEN 'High Discount'
        ELSE 'Very High Discount'
    END AS discount_band,
    COUNT(*) AS number_of_sales,
    ROUND(SUM(quantity * unit_price * (1 - discount_pct)), 2) AS net_revenue,
    ROUND(AVG(discount_pct) * 100, 2) AS avg_discount_pct
FROM sales
GROUP BY
    CASE
        WHEN discount_pct = 0 THEN 'No Discount'
        WHEN discount_pct > 0 AND discount_pct <= 0.05 THEN 'Low Discount'
        WHEN discount_pct > 0.05 AND discount_pct <= 0.10 THEN 'Moderate Discount'
        WHEN discount_pct > 0.10 AND discount_pct <= 0.15 THEN 'High Discount'
        ELSE 'Very High Discount'
    END
ORDER BY avg_discount_pct;


-- ============================================================
-- 5. Pricing leakage by product
-- Estimated leakage is calculated as list price revenue
-- minus actual net revenue.
-- ============================================================

WITH current_prices AS (
    SELECT
        product_id,
        list_price
    FROM prices
    WHERE valid_to IS NULL
),
pricing_leakage AS (
    SELECT
        p.product_name,
        p.category,
        ROUND(SUM(s.quantity * cp.list_price), 2) AS theoretical_revenue_at_list_price,
        ROUND(SUM(s.quantity * s.unit_price * (1 - s.discount_pct)), 2) AS actual_net_revenue,
        ROUND(
            SUM(s.quantity * cp.list_price)
            - SUM(s.quantity * s.unit_price * (1 - s.discount_pct)),
            2
        ) AS pricing_leakage
    FROM sales s
    INNER JOIN products p
        ON s.product_id = p.product_id
    INNER JOIN current_prices cp
        ON s.product_id = cp.product_id
    GROUP BY
        p.product_name,
        p.category
)
SELECT
    product_name,
    category,
    theoretical_revenue_at_list_price,
    actual_net_revenue,
    pricing_leakage,
    ROUND(pricing_leakage / theoretical_revenue_at_list_price * 100, 2) AS leakage_pct
FROM pricing_leakage
ORDER BY pricing_leakage DESC;


-- ============================================================
-- 6. High discount transactions
-- ============================================================

SELECT
    s.sale_id,
    s.sale_date,
    c.customer_name,
    p.product_name,
    sr.sales_rep_name,
    s.quantity,
    s.unit_price,
    ROUND(s.discount_pct * 100, 2) AS discount_pct,
    ROUND(s.quantity * s.unit_price * (1 - s.discount_pct), 2) AS net_revenue
FROM sales s
INNER JOIN customers c
    ON s.customer_id = c.customer_id
INNER JOIN products p
    ON s.product_id = p.product_id
INNER JOIN sales_reps sr
    ON s.sales_rep_id = sr.sales_rep_id
WHERE s.discount_pct >= 0.15
ORDER BY s.discount_pct DESC;


-- ============================================================
-- 7. Margin impact of discounting
-- ============================================================

WITH sale_margin AS (
    SELECT
        s.sale_id,
        s.sale_date,
        c.customer_name,
        p.product_name,
        sr.sales_rep_name,
        s.discount_pct,
        s.quantity * s.unit_price * (1 - s.discount_pct) AS net_revenue,
        s.quantity * p.standard_cost AS total_cost,
        (
            s.quantity * s.unit_price * (1 - s.discount_pct)
            - s.quantity * p.standard_cost
        ) AS gross_profit
    FROM sales s
    INNER JOIN customers c
        ON s.customer_id = c.customer_id
    INNER JOIN products p
        ON s.product_id = p.product_id
    INNER JOIN sales_reps sr
        ON s.sales_rep_id = sr.sales_rep_id
)
SELECT
    CASE
        WHEN discount_pct <= 0.05 THEN 'Low Discount'
        WHEN discount_pct <= 0.10 THEN 'Moderate Discount'
        WHEN discount_pct <= 0.15 THEN 'High Discount'
        ELSE 'Very High Discount'
    END AS discount_band,
    COUNT(*) AS number_of_sales,
    ROUND(SUM(net_revenue), 2) AS total_revenue,
    ROUND(SUM(gross_profit), 2) AS gross_profit,
    ROUND(SUM(gross_profit) / SUM(net_revenue) * 100, 2) AS gross_margin_pct
FROM sale_margin
GROUP BY
    CASE
        WHEN discount_pct <= 0.05 THEN 'Low Discount'
        WHEN discount_pct <= 0.10 THEN 'Moderate Discount'
        WHEN discount_pct <= 0.15 THEN 'High Discount'
        ELSE 'Very High Discount'
    END
ORDER BY gross_margin_pct DESC;