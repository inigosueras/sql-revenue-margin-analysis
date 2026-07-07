-- ============================================================
-- Project: Revenue & Margin Performance SQL Analysis
-- Script: 05_margin_analysis.sql
-- Author: Iñigo Serrano
-- Purpose: Analyze gross profit, gross margin, product
--          profitability and margin performance.
-- Database: SQLite
-- ============================================================


-- ============================================================
-- 1. Overall margin KPIs
-- ============================================================

SELECT
    ROUND(SUM(s.quantity * s.unit_price * (1 - s.discount_pct)), 2) AS total_revenue,
    ROUND(SUM(s.quantity * p.standard_cost), 2) AS total_cost,
    ROUND(
        SUM(s.quantity * s.unit_price * (1 - s.discount_pct))
        - SUM(s.quantity * p.standard_cost),
        2
    ) AS gross_profit,
    ROUND(
        (
            SUM(s.quantity * s.unit_price * (1 - s.discount_pct))
            - SUM(s.quantity * p.standard_cost)
        ) / SUM(s.quantity * s.unit_price * (1 - s.discount_pct)) * 100,
        2
    ) AS gross_margin_pct
FROM sales s
INNER JOIN products p
    ON s.product_id = p.product_id;


-- ============================================================
-- 2. Margin by product
-- ============================================================

SELECT
    p.product_name,
    p.category,
    ROUND(SUM(s.quantity * s.unit_price * (1 - s.discount_pct)), 2) AS total_revenue,
    ROUND(SUM(s.quantity * p.standard_cost), 2) AS total_cost,
    ROUND(
        SUM(s.quantity * s.unit_price * (1 - s.discount_pct))
        - SUM(s.quantity * p.standard_cost),
        2
    ) AS gross_profit,
    ROUND(
        (
            SUM(s.quantity * s.unit_price * (1 - s.discount_pct))
            - SUM(s.quantity * p.standard_cost)
        ) / SUM(s.quantity * s.unit_price * (1 - s.discount_pct)) * 100,
        2
    ) AS gross_margin_pct
FROM sales s
INNER JOIN products p
    ON s.product_id = p.product_id
GROUP BY
    p.product_name,
    p.category
ORDER BY gross_margin_pct ASC;


-- ============================================================
-- 3. Margin by customer
-- ============================================================

SELECT
    c.customer_name,
    c.customer_segment,
    c.country,
    ROUND(SUM(s.quantity * s.unit_price * (1 - s.discount_pct)), 2) AS total_revenue,
    ROUND(
        SUM(s.quantity * s.unit_price * (1 - s.discount_pct))
        - SUM(s.quantity * p.standard_cost),
        2
    ) AS gross_profit,
    ROUND(
        (
            SUM(s.quantity * s.unit_price * (1 - s.discount_pct))
            - SUM(s.quantity * p.standard_cost)
        ) / SUM(s.quantity * s.unit_price * (1 - s.discount_pct)) * 100,
        2
    ) AS gross_margin_pct
FROM sales s
INNER JOIN customers c
    ON s.customer_id = c.customer_id
INNER JOIN products p
    ON s.product_id = p.product_id
GROUP BY
    c.customer_name,
    c.customer_segment,
    c.country
ORDER BY gross_profit DESC;


-- ============================================================
-- 4. Margin by region
-- ============================================================

SELECT
    r.region_name,
    r.country,
    r.market_type,
    ROUND(SUM(s.quantity * s.unit_price * (1 - s.discount_pct)), 2) AS total_revenue,
    ROUND(
        SUM(s.quantity * s.unit_price * (1 - s.discount_pct))
        - SUM(s.quantity * p.standard_cost),
        2
    ) AS gross_profit,
    ROUND(
        (
            SUM(s.quantity * s.unit_price * (1 - s.discount_pct))
            - SUM(s.quantity * p.standard_cost)
        ) / SUM(s.quantity * s.unit_price * (1 - s.discount_pct)) * 100,
        2
    ) AS gross_margin_pct
FROM sales s
INNER JOIN customers c
    ON s.customer_id = c.customer_id
INNER JOIN regions r
    ON c.region_id = r.region_id
INNER JOIN products p
    ON s.product_id = p.product_id
GROUP BY
    r.region_name,
    r.country,
    r.market_type
ORDER BY gross_profit DESC;


-- ============================================================
-- 5. Products below target margin
-- ============================================================

WITH product_margin AS (
    SELECT
        p.product_name,
        p.category,
        p.target_margin_pct,
        ROUND(SUM(s.quantity * s.unit_price * (1 - s.discount_pct)), 2) AS total_revenue,
        ROUND(
            SUM(s.quantity * s.unit_price * (1 - s.discount_pct))
            - SUM(s.quantity * p.standard_cost),
            2
        ) AS gross_profit,
        (
            SUM(s.quantity * s.unit_price * (1 - s.discount_pct))
            - SUM(s.quantity * p.standard_cost)
        ) / SUM(s.quantity * s.unit_price * (1 - s.discount_pct)) AS actual_margin_pct
    FROM sales s
    INNER JOIN products p
        ON s.product_id = p.product_id
    GROUP BY
        p.product_name,
        p.category,
        p.target_margin_pct
)
SELECT
    product_name,
    category,
    ROUND(total_revenue, 2) AS total_revenue,
    ROUND(gross_profit, 2) AS gross_profit,
    ROUND(actual_margin_pct * 100, 2) AS actual_margin_pct,
    ROUND(target_margin_pct * 100, 2) AS target_margin_pct,
    ROUND((actual_margin_pct - target_margin_pct) * 100, 2) AS margin_gap_pct
FROM product_margin
WHERE actual_margin_pct < target_margin_pct
ORDER BY margin_gap_pct ASC;


-- ============================================================
-- 6. Product margin ranking using window function
-- ============================================================

WITH product_margin AS (
    SELECT
        p.product_name,
        p.category,
        ROUND(SUM(s.quantity * s.unit_price * (1 - s.discount_pct)), 2) AS total_revenue,
        ROUND(
            (
                SUM(s.quantity * s.unit_price * (1 - s.discount_pct))
                - SUM(s.quantity * p.standard_cost)
            ) / SUM(s.quantity * s.unit_price * (1 - s.discount_pct)) * 100,
            2
        ) AS gross_margin_pct
    FROM sales s
    INNER JOIN products p
        ON s.product_id = p.product_id
    GROUP BY
        p.product_name,
        p.category
)
SELECT
    product_name,
    category,
    total_revenue,
    gross_margin_pct,
    RANK() OVER (ORDER BY gross_margin_pct DESC) AS margin_rank
FROM product_margin
ORDER BY margin_rank;