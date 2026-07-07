-- ============================================================
-- Project: Revenue & Margin Performance SQL Analysis
-- Script: 10_executive_summary_queries.sql
-- Author: Iñigo Serrano
-- Purpose: Generate executive-level summary queries for
--          management reporting and final project insights.
-- Database: SQLite
-- ============================================================


-- ============================================================
-- 1. Executive KPI summary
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
    ) AS gross_margin_pct,
    ROUND(AVG(s.discount_pct) * 100, 2) AS avg_discount_pct,
    COUNT(DISTINCT s.customer_id) AS active_customers,
    COUNT(DISTINCT s.product_id) AS products_sold,
    COUNT(DISTINCT s.sales_rep_id) AS active_sales_reps
FROM sales s
INNER JOIN products p
    ON s.product_id = p.product_id;


-- ============================================================
-- 2. Top customers for management review
-- ============================================================

WITH customer_metrics AS (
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
        ) AS gross_margin_pct,
        ROUND(AVG(s.discount_pct) * 100, 2) AS avg_discount_pct
    FROM sales s
    INNER JOIN customers c
        ON s.customer_id = c.customer_id
    INNER JOIN products p
        ON s.product_id = p.product_id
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
    gross_profit,
    gross_margin_pct,
    avg_discount_pct
FROM customer_metrics
ORDER BY total_revenue DESC
LIMIT 10;


-- ============================================================
-- 3. Low-margin products for pricing review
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
    total_revenue,
    gross_profit,
    ROUND(actual_margin_pct * 100, 2) AS actual_margin_pct,
    ROUND(target_margin_pct * 100, 2) AS target_margin_pct,
    ROUND((actual_margin_pct - target_margin_pct) * 100, 2) AS margin_gap_pct
FROM product_margin
WHERE actual_margin_pct < target_margin_pct
ORDER BY margin_gap_pct ASC;


-- ============================================================
-- 4. Pricing opportunities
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
        ) AS pricing_leakage,
        ROUND(AVG(s.discount_pct) * 100, 2) AS avg_discount_pct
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
    ROUND(pricing_leakage / theoretical_revenue_at_list_price * 100, 2) AS leakage_pct,
    avg_discount_pct
FROM pricing_leakage
ORDER BY pricing_leakage DESC;


-- ============================================================
-- 5. Customer segmentation final output
-- ============================================================

WITH customer_metrics AS (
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
        ) AS gross_margin_pct,
        ROUND(AVG(s.discount_pct) * 100, 2) AS avg_discount_pct
    FROM customers c
    INNER JOIN sales s
        ON c.customer_id = s.customer_id
    INNER JOIN products p
        ON s.product_id = p.product_id
    GROUP BY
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
             AND cm.gross_margin_pct >= t.avg_margin
            THEN 'High Revenue / High Margin'
        WHEN cm.total_revenue >= t.avg_revenue
             AND cm.gross_margin_pct < t.avg_margin
            THEN 'High Revenue / Low Margin'
        WHEN cm.total_revenue < t.avg_revenue
             AND cm.gross_margin_pct >= t.avg_margin
            THEN 'Low Revenue / High Margin'
        ELSE 'Low Revenue / Low Margin'
    END AS profitability_segment,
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
-- 6. Sales rep performance final output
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
-- 7. CRM pipeline executive summary
-- ============================================================

SELECT
    COUNT(*) AS open_opportunities,
    ROUND(SUM(estimated_value), 2) AS open_pipeline_value,
    ROUND(SUM(estimated_value * probability_pct), 2) AS weighted_open_pipeline,
    ROUND(AVG(probability_pct) * 100, 2) AS avg_probability_pct
FROM opportunities
WHERE status = 'Open';


-- ============================================================
-- 8. Top open opportunities
-- ============================================================

SELECT
    c.customer_name,
    p.product_name,
    sr.sales_rep_name,
    o.stage,
    o.expected_close_date,
    ROUND(o.estimated_value, 2) AS estimated_value,
    ROUND(o.probability_pct * 100, 2) AS probability_pct,
    ROUND(o.estimated_value * o.probability_pct, 2) AS weighted_value
FROM opportunities o
INNER JOIN customers c
    ON o.customer_id = c.customer_id
INNER JOIN products p
    ON o.product_id = p.product_id
INNER JOIN sales_reps sr
    ON o.sales_rep_id = sr.sales_rep_id
WHERE o.status = 'Open'
ORDER BY weighted_value DESC
LIMIT 10;