-- ============================================================
-- Project: Revenue & Margin Performance SQL Analysis
-- Script: 04_revenue_analysis.sql
-- Author: Iñigo Serrano
-- Purpose: Analyze revenue performance by month, product,
--          customer, region and sales representative.
-- Database: SQLite
-- ============================================================


-- ============================================================
-- 1. Total revenue
-- ============================================================

SELECT
    ROUND(SUM(quantity * unit_price * (1 - discount_pct)), 2) AS total_revenue
FROM sales;


-- ============================================================
-- 2. Monthly revenue
-- ============================================================

SELECT
    strftime('%Y-%m', sale_date) AS sales_month,
    ROUND(SUM(quantity * unit_price * (1 - discount_pct)), 2) AS total_revenue
FROM sales
GROUP BY strftime('%Y-%m', sale_date)
ORDER BY sales_month;


-- ============================================================
-- 3. Revenue by product
-- ============================================================

SELECT
    p.product_name,
    p.category,
    ROUND(SUM(s.quantity * s.unit_price * (1 - s.discount_pct)), 2) AS total_revenue,
    SUM(s.quantity) AS units_sold
FROM sales s
INNER JOIN products p
    ON s.product_id = p.product_id
GROUP BY
    p.product_name,
    p.category
ORDER BY total_revenue DESC;


-- ============================================================
-- 4. Revenue by customer
-- ============================================================

SELECT
    c.customer_name,
    c.customer_segment,
    c.country,
    ROUND(SUM(s.quantity * s.unit_price * (1 - s.discount_pct)), 2) AS total_revenue
FROM sales s
INNER JOIN customers c
    ON s.customer_id = c.customer_id
GROUP BY
    c.customer_name,
    c.customer_segment,
    c.country
ORDER BY total_revenue DESC;


-- ============================================================
-- 5. Revenue by region
-- ============================================================

SELECT
    r.region_name,
    r.country,
    r.market_type,
    ROUND(SUM(s.quantity * s.unit_price * (1 - s.discount_pct)), 2) AS total_revenue
FROM sales s
INNER JOIN customers c
    ON s.customer_id = c.customer_id
INNER JOIN regions r
    ON c.region_id = r.region_id
GROUP BY
    r.region_name,
    r.country,
    r.market_type
ORDER BY total_revenue DESC;


-- ============================================================
-- 6. Revenue by sales representative
-- ============================================================

SELECT
    sr.sales_rep_name,
    sr.team,
    ROUND(SUM(s.quantity * s.unit_price * (1 - s.discount_pct)), 2) AS total_revenue
FROM sales s
INNER JOIN sales_reps sr
    ON s.sales_rep_id = sr.sales_rep_id
GROUP BY
    sr.sales_rep_name,
    sr.team
ORDER BY total_revenue DESC;


-- ============================================================
-- 7. Top 5 customers by revenue using window function
-- ============================================================

WITH customer_revenue AS (
    SELECT
        c.customer_name,
        c.customer_segment,
        c.country,
        ROUND(SUM(s.quantity * s.unit_price * (1 - s.discount_pct)), 2) AS total_revenue
    FROM sales s
    INNER JOIN customers c
        ON s.customer_id = c.customer_id
    GROUP BY
        c.customer_name,
        c.customer_segment,
        c.country
),
ranked_customers AS (
    SELECT
        customer_name,
        customer_segment,
        country,
        total_revenue,
        RANK() OVER (ORDER BY total_revenue DESC) AS revenue_rank
    FROM customer_revenue
)
SELECT
    customer_name,
    customer_segment,
    country,
    total_revenue,
    revenue_rank
FROM ranked_customers
WHERE revenue_rank <= 5
ORDER BY revenue_rank;


-- ============================================================
-- 8. Revenue contribution by customer
-- ============================================================

WITH customer_revenue AS (
    SELECT
        c.customer_name,
        ROUND(SUM(s.quantity * s.unit_price * (1 - s.discount_pct)), 2) AS customer_revenue
    FROM sales s
    INNER JOIN customers c
        ON s.customer_id = c.customer_id
    GROUP BY c.customer_name
),
total_revenue AS (
    SELECT
        SUM(customer_revenue) AS company_revenue
    FROM customer_revenue
)
SELECT
    cr.customer_name,
    cr.customer_revenue,
    ROUND(cr.customer_revenue / tr.company_revenue * 100, 2) AS revenue_share_pct
FROM customer_revenue cr
CROSS JOIN total_revenue tr
ORDER BY cr.customer_revenue DESC;


-- ============================================================
-- 9. Monthly revenue trend with previous month comparison
-- ============================================================

WITH monthly_revenue AS (
    SELECT
        strftime('%Y-%m', sale_date) AS sales_month,
        ROUND(SUM(quantity * unit_price * (1 - discount_pct)), 2) AS total_revenue
    FROM sales
    GROUP BY strftime('%Y-%m', sale_date)
),
monthly_with_lag AS (
    SELECT
        sales_month,
        total_revenue,
        LAG(total_revenue) OVER (ORDER BY sales_month) AS previous_month_revenue
    FROM monthly_revenue
)
SELECT
    sales_month,
    total_revenue,
    previous_month_revenue,
    ROUND(
        (total_revenue - previous_month_revenue) / previous_month_revenue * 100,
        2
    ) AS revenue_growth_pct
FROM monthly_with_lag
ORDER BY sales_month;