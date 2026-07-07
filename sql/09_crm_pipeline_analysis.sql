-- ============================================================
-- Project: Revenue & Margin Performance SQL Analysis
-- Script: 09_crm_pipeline_analysis.sql
-- Author: Iñigo Serrano
-- Purpose: Analyze CRM pipeline, weighted pipeline, opportunity
--          stages and sales forecast.
-- Database: SQLite
-- ============================================================


-- ============================================================
-- 1. Pipeline overview
-- ============================================================

SELECT
    COUNT(*) AS total_opportunities,
    ROUND(SUM(estimated_value), 2) AS total_pipeline_value,
    ROUND(SUM(estimated_value * probability_pct), 2) AS weighted_pipeline_value
FROM opportunities;


-- ============================================================
-- 2. Open pipeline overview
-- ============================================================

SELECT
    COUNT(*) AS open_opportunities,
    ROUND(SUM(estimated_value), 2) AS open_pipeline_value,
    ROUND(SUM(estimated_value * probability_pct), 2) AS weighted_open_pipeline
FROM opportunities
WHERE status = 'Open';


-- ============================================================
-- 3. Pipeline by stage
-- ============================================================

SELECT
    stage,
    status,
    COUNT(*) AS number_of_opportunities,
    ROUND(SUM(estimated_value), 2) AS pipeline_value,
    ROUND(SUM(estimated_value * probability_pct), 2) AS weighted_pipeline_value,
    ROUND(AVG(probability_pct) * 100, 2) AS avg_probability_pct
FROM opportunities
GROUP BY
    stage,
    status
ORDER BY weighted_pipeline_value DESC;


-- ============================================================
-- 4. Pipeline by sales representative
-- ============================================================

SELECT
    sr.sales_rep_name,
    sr.team,
    COUNT(o.opportunity_id) AS number_of_opportunities,
    ROUND(SUM(o.estimated_value), 2) AS pipeline_value,
    ROUND(SUM(o.estimated_value * o.probability_pct), 2) AS weighted_pipeline_value
FROM opportunities o
INNER JOIN sales_reps sr
    ON o.sales_rep_id = sr.sales_rep_id
WHERE o.status = 'Open'
GROUP BY
    sr.sales_rep_name,
    sr.team
ORDER BY weighted_pipeline_value DESC;


-- ============================================================
-- 5. Pipeline by customer
-- ============================================================

SELECT
    c.customer_name,
    c.customer_segment,
    c.country,
    COUNT(o.opportunity_id) AS number_of_opportunities,
    ROUND(SUM(o.estimated_value), 2) AS pipeline_value,
    ROUND(SUM(o.estimated_value * o.probability_pct), 2) AS weighted_pipeline_value
FROM opportunities o
INNER JOIN customers c
    ON o.customer_id = c.customer_id
WHERE o.status = 'Open'
GROUP BY
    c.customer_name,
    c.customer_segment,
    c.country
ORDER BY weighted_pipeline_value DESC;


-- ============================================================
-- 6. Pipeline by product
-- ============================================================

SELECT
    p.product_name,
    p.category,
    COUNT(o.opportunity_id) AS number_of_opportunities,
    ROUND(SUM(o.estimated_value), 2) AS pipeline_value,
    ROUND(SUM(o.estimated_value * o.probability_pct), 2) AS weighted_pipeline_value
FROM opportunities o
INNER JOIN products p
    ON o.product_id = p.product_id
WHERE o.status = 'Open'
GROUP BY
    p.product_name,
    p.category
ORDER BY weighted_pipeline_value DESC;


-- ============================================================
-- 7. Highest value open opportunities
-- ============================================================

SELECT
    o.opportunity_id,
    c.customer_name,
    p.product_name,
    sr.sales_rep_name,
    o.stage,
    o.status,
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
ORDER BY weighted_value DESC;


-- ============================================================
-- 8. Opportunity risk classification
-- ============================================================

SELECT
    o.opportunity_id,
    c.customer_name,
    p.product_name,
    sr.sales_rep_name,
    o.stage,
    o.expected_close_date,
    ROUND(o.estimated_value, 2) AS estimated_value,
    ROUND(o.probability_pct * 100, 2) AS probability_pct,
    ROUND(o.estimated_value * o.probability_pct, 2) AS weighted_value,
    CASE
        WHEN o.probability_pct >= 0.75 THEN 'High Confidence'
        WHEN o.probability_pct >= 0.50 THEN 'Medium Confidence'
        ELSE 'At Risk'
    END AS opportunity_risk
FROM opportunities o
INNER JOIN customers c
    ON o.customer_id = c.customer_id
INNER JOIN products p
    ON o.product_id = p.product_id
INNER JOIN sales_reps sr
    ON o.sales_rep_id = sr.sales_rep_id
WHERE o.status = 'Open'
ORDER BY o.probability_pct ASC, weighted_value DESC;


-- ============================================================
-- 9. Win rate based on closed opportunities
-- ============================================================

SELECT
    COUNT(*) AS closed_opportunities,
    SUM(CASE WHEN status = 'Won' THEN 1 ELSE 0 END) AS won_opportunities,
    SUM(CASE WHEN status = 'Lost' THEN 1 ELSE 0 END) AS lost_opportunities,
    ROUND(
        SUM(CASE WHEN status = 'Won' THEN 1 ELSE 0 END) * 1.0
        / COUNT(*) * 100,
        2
    ) AS win_rate_pct
FROM opportunities
WHERE status IN ('Won', 'Lost');


-- ============================================================
-- 10. Expected closing month forecast
-- ============================================================

SELECT
    strftime('%Y-%m', expected_close_date) AS expected_close_month,
    COUNT(*) AS open_opportunities,
    ROUND(SUM(estimated_value), 2) AS pipeline_value,
    ROUND(SUM(estimated_value * probability_pct), 2) AS weighted_pipeline_value
FROM opportunities
WHERE status = 'Open'
GROUP BY strftime('%Y-%m', expected_close_date)
ORDER BY expected_close_month;