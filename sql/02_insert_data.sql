-- ============================================================
-- Project: Revenue & Margin Performance SQL Analysis
-- Script: 02_insert_data.sql
-- Author: Iñigo Serrano
-- Purpose: Insert realistic simulated business data into the
--          revenue and margin analysis database.
-- Database: SQLite
-- ============================================================


-- ============================================================
-- Clear existing data
-- ============================================================

DELETE FROM sales;
DELETE FROM prices;
DELETE FROM opportunities;
DELETE FROM customers;
DELETE FROM products;
DELETE FROM sales_reps;
DELETE FROM regions;


-- ============================================================
-- Insert regions
-- ============================================================

INSERT INTO regions (region_id, region_name, country, market_type) VALUES
(1, 'Geneva Region', 'Switzerland', 'Premium Market'),
(2, 'Vaud Region', 'Switzerland', 'Premium Market'),
(3, 'Zurich Region', 'Switzerland', 'Premium Market'),
(4, 'Lyon Region', 'France', 'Mature Market'),
(5, 'Milan Region', 'Italy', 'Mature Market'),
(6, 'Barcelona Region', 'Spain', 'Growth Market');


-- ============================================================
-- Insert customers
-- ============================================================

INSERT INTO customers (customer_id, customer_name, industry, country, region_id, customer_segment, signup_date) VALUES
(1, 'Alpine Pharma Group', 'Pharma', 'Switzerland', 1, 'Enterprise', '2021-01-15'),
(2, 'Leman Retail Partners', 'Retail', 'Switzerland', 2, 'Mid-Market', '2021-03-22'),
(3, 'Zurich Industrial AG', 'Manufacturing', 'Switzerland', 3, 'Enterprise', '2020-11-10'),
(4, 'Helvetic Food Services', 'Food Service', 'Switzerland', 1, 'Mid-Market', '2022-02-08'),
(5, 'Vaud Medical Supplies', 'Healthcare', 'Switzerland', 2, 'Enterprise', '2020-06-17'),
(6, 'Rhone Distribution', 'Distribution', 'France', 4, 'Mid-Market', '2021-07-13'),
(7, 'Lyon Office Solutions', 'Office Supplies', 'France', 4, 'SMB', '2022-05-19'),
(8, 'Milano Tech Components', 'Technology', 'Italy', 5, 'Enterprise', '2020-09-03'),
(9, 'North Italy Retailers', 'Retail', 'Italy', 5, 'Mid-Market', '2021-12-01'),
(10, 'Catalonia Business Supply', 'Distribution', 'Spain', 6, 'Mid-Market', '2022-01-25'),
(11, 'Barcelona Hospitality Group', 'Hospitality', 'Spain', 6, 'SMB', '2022-09-14'),
(12, 'Swiss Precision Tools', 'Manufacturing', 'Switzerland', 3, 'Enterprise', '2021-04-30');


-- ============================================================
-- Insert products
-- ============================================================

INSERT INTO products (product_id, product_name, category, standard_cost, target_margin_pct) VALUES
(1, 'Premium Analytics Suite', 'Software', 180.00, 0.55),
(2, 'CRM Automation Pack', 'Software', 120.00, 0.50),
(3, 'Revenue Optimization Module', 'Software', 150.00, 0.52),
(4, 'Sales Reporting License', 'Software', 80.00, 0.48),
(5, 'Enterprise Support Plan', 'Service', 60.00, 0.60),
(6, 'Implementation Package', 'Service', 350.00, 0.45),
(7, 'Data Integration Connector', 'Technology', 220.00, 0.42),
(8, 'Commercial Dashboard Template', 'BI Product', 90.00, 0.50),
(9, 'Pricing Benchmark Report', 'BI Product', 70.00, 0.58),
(10, 'CRM Training Session', 'Service', 100.00, 0.55);


-- ============================================================
-- Insert sales reps
-- ============================================================

INSERT INTO sales_reps (sales_rep_id, sales_rep_name, team, region_id, hire_date) VALUES
(1, 'Claire Dubois', 'Enterprise Sales', 1, '2019-03-01'),
(2, 'Marc Keller', 'Enterprise Sales', 3, '2020-06-15'),
(3, 'Sophie Martin', 'Mid-Market Sales', 2, '2021-02-10'),
(4, 'Luca Romano', 'Southern Europe Sales', 5, '2020-09-20'),
(5, 'Carlos Vidal', 'Southern Europe Sales', 6, '2021-05-12'),
(6, 'Julien Moreau', 'France Sales', 4, '2022-01-18');


-- ============================================================
-- Insert prices
-- ============================================================

INSERT INTO prices (price_id, product_id, valid_from, valid_to, list_price) VALUES
(1, 1, '2024-01-01', '2024-12-31', 420.00),
(2, 2, '2024-01-01', '2024-12-31', 280.00),
(3, 3, '2024-01-01', '2024-12-31', 340.00),
(4, 4, '2024-01-01', '2024-12-31', 180.00),
(5, 5, '2024-01-01', '2024-12-31', 160.00),
(6, 6, '2024-01-01', '2024-12-31', 700.00),
(7, 7, '2024-01-01', '2024-12-31', 420.00),
(8, 8, '2024-01-01', '2024-12-31', 210.00),
(9, 9, '2024-01-01', '2024-12-31', 190.00),
(10, 10, '2024-01-01', '2024-12-31', 240.00),
(11, 1, '2025-01-01', NULL, 450.00),
(12, 2, '2025-01-01', NULL, 300.00),
(13, 3, '2025-01-01', NULL, 365.00),
(14, 4, '2025-01-01', NULL, 195.00),
(15, 5, '2025-01-01', NULL, 175.00),
(16, 6, '2025-01-01', NULL, 760.00),
(17, 7, '2025-01-01', NULL, 445.00),
(18, 8, '2025-01-01', NULL, 230.00),
(19, 9, '2025-01-01', NULL, 205.00),
(20, 10, '2025-01-01', NULL, 260.00);


-- ============================================================
-- Insert sales
-- Revenue will be calculated in queries as:
-- quantity * unit_price * (1 - discount_pct)
-- ============================================================

INSERT INTO sales (sale_id, sale_date, customer_id, product_id, sales_rep_id, quantity, unit_price, discount_pct) VALUES
(1, '2025-01-12', 1, 1, 1, 35, 450.00, 0.05),
(2, '2025-01-15', 3, 3, 2, 28, 365.00, 0.08),
(3, '2025-01-20', 5, 6, 3, 10, 760.00, 0.03),
(4, '2025-02-02', 2, 2, 3, 42, 300.00, 0.12),
(5, '2025-02-08', 8, 7, 4, 25, 445.00, 0.15),
(6, '2025-02-16', 10, 8, 5, 50, 230.00, 0.10),
(7, '2025-03-04', 4, 5, 1, 60, 175.00, 0.04),
(8, '2025-03-10', 6, 4, 6, 80, 195.00, 0.18),
(9, '2025-03-17', 12, 1, 2, 30, 450.00, 0.06),
(10, '2025-03-25', 9, 9, 4, 45, 205.00, 0.14),

(11, '2025-04-03', 1, 3, 1, 26, 365.00, 0.05),
(12, '2025-04-11', 7, 10, 6, 20, 260.00, 0.08),
(13, '2025-04-19', 11, 4, 5, 65, 195.00, 0.20),
(14, '2025-05-01', 5, 1, 3, 40, 450.00, 0.04),
(15, '2025-05-09', 8, 2, 4, 55, 300.00, 0.16),
(16, '2025-05-18', 3, 7, 2, 22, 445.00, 0.07),
(17, '2025-06-02', 2, 8, 3, 70, 230.00, 0.11),
(18, '2025-06-14', 10, 5, 5, 75, 175.00, 0.09),
(19, '2025-06-22', 6, 9, 6, 38, 205.00, 0.13),
(20, '2025-06-30', 12, 6, 2, 12, 760.00, 0.05),

(21, '2025-07-05', 1, 7, 1, 18, 445.00, 0.04),
(22, '2025-07-13', 4, 2, 1, 36, 300.00, 0.07),
(23, '2025-07-20', 9, 8, 4, 62, 230.00, 0.18),
(24, '2025-08-01', 3, 1, 2, 45, 450.00, 0.06),
(25, '2025-08-09', 5, 3, 3, 32, 365.00, 0.04),
(26, '2025-08-17', 11, 10, 5, 28, 260.00, 0.22),
(27, '2025-09-03', 8, 6, 4, 14, 760.00, 0.12),
(28, '2025-09-11', 6, 4, 6, 95, 195.00, 0.19),
(29, '2025-09-21', 10, 9, 5, 44, 205.00, 0.11),
(30, '2025-10-02', 2, 5, 3, 88, 175.00, 0.08),

(31, '2025-10-12', 12, 3, 2, 34, 365.00, 0.06),
(32, '2025-10-21', 7, 8, 6, 40, 230.00, 0.15),
(33, '2025-11-04', 1, 6, 1, 16, 760.00, 0.03),
(34, '2025-11-13', 3, 2, 2, 58, 300.00, 0.09),
(35, '2025-11-22', 9, 7, 4, 20, 445.00, 0.17),
(36, '2025-12-03', 5, 1, 3, 38, 450.00, 0.04),
(37, '2025-12-10', 8, 3, 4, 30, 365.00, 0.13),
(38, '2025-12-16', 4, 9, 1, 52, 205.00, 0.06),
(39, '2025-12-21', 10, 4, 5, 74, 195.00, 0.16),
(40, '2025-12-28', 6, 10, 6, 24, 260.00, 0.10);


-- ============================================================
-- Insert opportunities
-- ============================================================

INSERT INTO opportunities (opportunity_id, customer_id, sales_rep_id, product_id, opportunity_date, expected_close_date, stage, status, estimated_value, probability_pct) VALUES
(1, 1, 1, 3, '2025-10-01', '2026-01-15', 'Proposal', 'Open', 32000.00, 0.70),
(2, 3, 2, 1, '2025-10-08', '2026-02-01', 'Negotiation', 'Open', 45000.00, 0.80),
(3, 5, 3, 6, '2025-10-12', '2026-01-30', 'Qualification', 'Open', 28000.00, 0.40),
(4, 8, 4, 7, '2025-11-02', '2026-02-15', 'Proposal', 'Open', 22000.00, 0.65),
(5, 10, 5, 8, '2025-11-10', '2026-03-01', 'Qualification', 'Open', 16000.00, 0.35),
(6, 2, 3, 2, '2025-11-18', '2026-02-20', 'Negotiation', 'Open', 18000.00, 0.75),
(7, 6, 6, 4, '2025-12-01', '2026-03-10', 'Proposal', 'Open', 14000.00, 0.60),
(8, 12, 2, 1, '2025-12-05', '2026-03-15', 'Negotiation', 'Open', 38000.00, 0.85),
(9, 4, 1, 5, '2025-09-15', '2025-12-20', 'Closed Won', 'Won', 12000.00, 1.00),
(10, 11, 5, 10, '2025-09-20', '2025-12-10', 'Closed Lost', 'Lost', 9000.00, 0.00),
(11, 9, 4, 9, '2025-10-25', '2026-01-25', 'Proposal', 'Open', 13000.00, 0.55),
(12, 7, 6, 8, '2025-11-28', '2026-02-28', 'Qualification', 'Open', 8000.00, 0.30);