-- ============================================================
-- Project: Revenue & Margin Performance SQL Analysis
-- Script: 07_customer_segmentation.sql
-- Author: Iñigo Serrano
-- Purpose: Segment customers based on revenue, profitability,
--          margin and commercial priority.
-- Database: SQLite
-- ============================================================


-- ============================================================
-- 1. Customer profitability base table
-- ============================================================

WITH customer_metrics AS (
    SELECT
        c.customer_id,
        c.customer_name,
        c.customer_segment,
        c.country,
        c.industry,
        COUNT(s.sale_id) AS number_of_orders,
        SUM(s.quantity) AS total_units,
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
    FROM customers c
    INNER JOIN sales s
        ON c.customer_id = s.customer_id
    INNER JOIN products p
        ON s.product_id = p.product_id
    GROUP BY
        c.customer_id,
        c.customer_name,
        c.customer_segment,
        c.country,
        c.industry
)
SELECT *
FROM customer_metrics
ORDER BY total_revenue DESC;


-- ============================================================
-- 2. Customer ABC segmentation by revenue
-- ============================================================

WITH customer_revenue AS (
    SELECT
        c.customer_id,
        c.customer_name,
        c.customer_segment,
        c.country,
        ROUND(SUM(s.quantity * s.unit_price * (1 - s.discount_pct)), 2) AS total_revenue
    FROM customers c
    INNER JOIN sales s
        ON c.customer_id = s.customer_id
    GROUP BY
        c.customer_id,
        c.customer_name,
        c.customer_segment,
        c.country
),
revenue_with_share AS (
    SELECT
        customer_id,
        customer_name,
        customer_segment,
        country,
        total_revenue,
        ROUND(
            total_revenue / SUM(total_revenue) OVER () * 100,
            2
        ) AS revenue_share_pct,
        ROUND(
            SUM(total_revenue) OVER (
                ORDER BY total_revenue DESC
                ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
            ) / SUM(total_revenue) OVER () * 100,
            2
        ) AS cumulative_revenue_pct
    FROM customer_revenue
)
SELECT
    customer_id,
    customer_name,
    customer_segment,
    country,
    total_revenue,
    revenue_share_pct,
    cumulative_revenue_pct,
    CASE
        WHEN cumulative_revenue_pct <= 70 THEN 'A - Strategic'
        WHEN cumulative_revenue_pct <= 90 THEN 'B - Core'
        ELSE 'C - Long Tail'
    END AS abc_segment
FROM revenue_with_share
ORDER BY total_revenue DESC;


-- ============================================================
-- 3. Customer segmentation by revenue and margin
-- ============================================================

WITH customer_metrics AS (
    SELECT
        c.customer_id,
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
    FROM customers c
    INNER JOIN sales s
        ON c.customer_id = s.customer_id
    INNER JOIN products p
        ON s.product_id = p.product_id
    GROUP BY
        c.customer_id,
        c.customer_name,
        c.customer_segment,
        c.country
),
thresholds AS (
    SELECT
        AVG(total_revenue) AS avg_revenue,
        AVG(gross_margin_pct) AS avg_margin
    FROM customer_metrics
)
SELECT
    cm.customer_id,
    cm.customer_name,
    cm.customer_segment,
    cm.country,
    cm.total_revenue,
    cm.gross_profit,
    cm.gross_margin_pct,
    CASE
        WHEN cm.total_revenue >= t.avg_revenue
             AND cm.gross_margin_pct >= t.avg_margin
            THEN 'High Revenue / High Margin'
        WHEN cm.total_revenue >= t.avg_revenue
             AND cm.gross_margin_pct < t.avg_margin
            THEN 'High Revenue / Low Margin'
        WHEN cm.total_revenue < t.avg_revenue
             AND cm.gross_margin_pct >= t.avg_margin
            THEN 'Low Revenue / High Margin'
        ELSE 'Low Revenue / Low Margin'
    END AS profitability_segment
FROM customer_metrics cm
CROSS JOIN thresholds t
ORDER BY cm.total_revenue DESC;


-- ============================================================
-- 4. Commercial action recommendation by customer
-- ============================================================

WITH customer_metrics AS (
    SELECT
        c.customer_id,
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
        ) AS gross_margin_pct,
        ROUND(AVG(s.discount_pct) * 100, 2) AS avg_discount_pct
    FROM customers c
    INNER JOIN sales s
        ON c.customer_id = s.customer_id
    INNER JOIN products p
        ON s.product_id = p.product_id
    GROUP BY
        c.customer_id,
        c.customer_name,
        c.customer_segment,
        c.country
),
thresholds AS (
    SELECT
        AVG(total_revenue) AS avg_revenue,
        AVG(gross_margin_pct) AS avg_margin
    FROM customer_metrics
)
SELECT
    cm.customer_name,
    cm.customer_segment,
    cm.country,
    cm.total_revenue,
    cm.gross_profit,
    cm.gross_margin_pct,
    cm.avg_discount_pct,
    CASE
        WHEN cm.total_revenue >= t.avg_revenue
             AND cm.gross_margin_pct < t.avg_margin
            THEN 'Review pricing and discount conditions'
        WHEN cm.total_revenue >= t.avg_revenue
             AND cm.gross_margin_pct >= t.avg_margin
            THEN 'Protect and prioritize as strategic account'
        WHEN cm.total_revenue < t.avg_revenue
             AND cm.gross_margin_pct >= t.avg_margin
            THEN 'Explore upsell potential'
        ELSE 'Monitor profitability before investing more sales effort'
    END AS recommended_action
FROM customer_metrics cm
CROSS JOIN thresholds t
ORDER BY cm.total_revenue DESC;


-- ============================================================
-- 5. Customer revenue ranking with NTILE
-- ============================================================

WITH customer_revenue AS (
    SELECT
        c.customer_name,
        c.customer_segment,
        c.country,
        ROUND(SUM(s.quantity * s.unit_price * (1 - s.discount_pct)), 2) AS total_revenue
    FROM customers c
    INNER JOIN sales s
        ON c.customer_id = s.customer_id
    GROUP BY
        c.customer_name,
        c.customer_segment,
        c.country
)
SELECT
    customer_name,
    customer_segment,
    country,
    total_revenue,
    NTILE(4) OVER (ORDER BY total_revenue DESC) AS revenue_quartile
FROM customer_revenue
ORDER BY revenue_quartile, total_revenue DESC;