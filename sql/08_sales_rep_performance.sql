-- ============================================================
-- Project: Revenue & Margin Performance SQL Analysis
-- Script: 08_sales_rep_performance.sql
-- Author: Iñigo Serrano
-- Purpose: Analyze sales representative performance based on
--          revenue, gross profit, margin and discount behavior.
-- Database: SQLite
-- ============================================================


-- ============================================================
-- 1. Sales rep performance overview
-- ============================================================

SELECT
    sr.sales_rep_name,
    sr.team,
    r.region_name,
    COUNT(s.sale_id) AS number_of_sales,
    SUM(s.quantity) AS units_sold,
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
    ) AS gross_margin_pct,
    ROUND(AVG(s.discount_pct) * 100, 2) AS avg_discount_pct
FROM sales s
INNER JOIN sales_reps sr
    ON s.sales_rep_id = sr.sales_rep_id
INNER JOIN regions r
    ON sr.region_id = r.region_id
INNER JOIN products p
    ON s.product_id = p.product_id
GROUP BY
    sr.sales_rep_name,
    sr.team,
    r.region_name
ORDER BY total_revenue DESC;


-- ============================================================
-- 2. Sales rep revenue ranking
-- ============================================================

WITH rep_revenue AS (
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
)
SELECT
    sales_rep_name,
    team,
    total_revenue,
    RANK() OVER (ORDER BY total_revenue DESC) AS revenue_rank
FROM rep_revenue
ORDER BY revenue_rank;


-- ============================================================
-- 3. Sales rep gross profit ranking
-- ============================================================

WITH rep_profit AS (
    SELECT
        sr.sales_rep_name,
        sr.team,
        ROUND(
            SUM(s.quantity * s.unit_price * (1 - s.discount_pct))
            - SUM(s.quantity * p.standard_cost),
            2
        ) AS gross_profit
    FROM sales s
    INNER JOIN sales_reps sr
        ON s.sales_rep_id = sr.sales_rep_id
    INNER JOIN products p
        ON s.product_id = p.product_id
    GROUP BY
        sr.sales_rep_name,
        sr.team
)
SELECT
    sales_rep_name,
    team,
    gross_profit,
    RANK() OVER (ORDER BY gross_profit DESC) AS profit_rank
FROM rep_profit
ORDER BY profit_rank;


-- ============================================================
-- 4. Discount behavior by sales rep
-- ============================================================

SELECT
    sr.sales_rep_name,
    sr.team,
    COUNT(s.sale_id) AS number_of_sales,
    ROUND(AVG(s.discount_pct) * 100, 2) AS avg_discount_pct,
    ROUND(MAX(s.discount_pct) * 100, 2) AS max_discount_pct,
    ROUND(SUM(s.quantity * s.unit_price * s.discount_pct), 2) AS estimated_discount_value
FROM sales s
INNER JOIN sales_reps sr
    ON s.sales_rep_id = sr.sales_rep_id
GROUP BY
    sr.sales_rep_name,
    sr.team
ORDER BY avg_discount_pct DESC;


-- ============================================================
-- 5. Sales rep performance classification
-- ============================================================

WITH rep_metrics AS (
    SELECT
        sr.sales_rep_name,
        sr.team,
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
        ) AS gross_margin_pct,
        ROUND(AVG(s.discount_pct) * 100, 2) AS avg_discount_pct
    FROM sales s
    INNER JOIN sales_reps sr
        ON s.sales_rep_id = sr.sales_rep_id
    INNER JOIN products p
        ON s.product_id = p.product_id
    GROUP BY
        sr.sales_rep_name,
        sr.team
),
thresholds AS (
    SELECT
        AVG(total_revenue) AS avg_revenue,
        AVG(gross_margin_pct) AS avg_margin,
        AVG(avg_discount_pct) AS avg_discount
    FROM rep_metrics
)
SELECT
    rm.sales_rep_name,
    rm.team,
    rm.total_revenue,
    rm.gross_profit,
    rm.gross_margin_pct,
    rm.avg_discount_pct,
    CASE
        WHEN rm.total_revenue >= t.avg_revenue
             AND rm.gross_margin_pct >= t.avg_margin
             AND rm.avg_discount_pct <= t.avg_discount
            THEN 'High performer'
        WHEN rm.total_revenue >= t.avg_revenue
             AND rm.avg_discount_pct > t.avg_discount
            THEN 'Revenue strong but discount-heavy'
        WHEN rm.total_revenue < t.avg_revenue
             AND rm.gross_margin_pct >= t.avg_margin
            THEN 'Profitable but needs volume growth'
        ELSE 'Needs commercial review'
    END AS performance_segment
FROM rep_metrics rm
CROSS JOIN thresholds t
ORDER BY rm.total_revenue DESC;


-- ============================================================
-- 6. Sales rep contribution to company revenue
-- ============================================================

WITH rep_revenue AS (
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
)
SELECT
    sales_rep_name,
    team,
    total_revenue,
    ROUND(total_revenue / SUM(total_revenue) OVER () * 100, 2) AS revenue_share_pct
FROM rep_revenue
ORDER BY total_revenue DESC;