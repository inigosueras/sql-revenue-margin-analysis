-- ============================================================
-- Project: Revenue & Margin Performance SQL Analysis
-- Script: 01_create_tables.sql
-- Author: Iñigo Serrano
-- Purpose: Create the core database schema for a B2B revenue,
--          margin, pricing and commercial performance analysis.
-- ============================================================


-- Drop existing tables if they already exist.
-- This allows the script to be re-run safely during development.

DROP TABLE IF EXISTS sales;
DROP TABLE IF EXISTS prices;
DROP TABLE IF EXISTS opportunities;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS sales_reps;
DROP TABLE IF EXISTS regions;


-- ============================================================
-- Table: regions
-- Description:
-- Stores geographic and commercial market information.
-- ============================================================

CREATE TABLE regions (
    region_id INTEGER PRIMARY KEY,
    region_name TEXT NOT NULL,
    country TEXT NOT NULL,
    market_type TEXT NOT NULL
);


-- ============================================================
-- Table: customers
-- Description:
-- Stores customer master data, including industry, country,
-- region and customer segment.
-- ============================================================

CREATE TABLE customers (
    customer_id INTEGER PRIMARY KEY,
    customer_name TEXT NOT NULL,
    industry TEXT NOT NULL,
    country TEXT NOT NULL,
    region_id INTEGER NOT NULL,
    customer_segment TEXT NOT NULL,
    signup_date DATE NOT NULL,

    FOREIGN KEY (region_id) REFERENCES regions(region_id)
);


-- ============================================================
-- Table: products
-- Description:
-- Stores product master data, including category, standard cost
-- and target margin.
-- ============================================================

CREATE TABLE products (
    product_id INTEGER PRIMARY KEY,
    product_name TEXT NOT NULL,
    category TEXT NOT NULL,
    standard_cost REAL NOT NULL,
    target_margin_pct REAL NOT NULL
);


-- ============================================================
-- Table: sales_reps
-- Description:
-- Stores sales representative information, including team,
-- region and hire date.
-- ============================================================

CREATE TABLE sales_reps (
    sales_rep_id INTEGER PRIMARY KEY,
    sales_rep_name TEXT NOT NULL,
    team TEXT NOT NULL,
    region_id INTEGER NOT NULL,
    hire_date DATE NOT NULL,

    FOREIGN KEY (region_id) REFERENCES regions(region_id)
);


-- ============================================================
-- Table: prices
-- Description:
-- Stores historical list prices by product and validity period.
-- This allows pricing performance analysis over time.
-- ============================================================

CREATE TABLE prices (
    price_id INTEGER PRIMARY KEY,
    product_id INTEGER NOT NULL,
    valid_from DATE NOT NULL,
    valid_to DATE,
    list_price REAL NOT NULL,

    FOREIGN KEY (product_id) REFERENCES products(product_id)
);


-- ============================================================
-- Table: sales
-- Description:
-- Stores transactional sales data. This is the main fact table
-- for revenue, margin, discount and commercial performance analysis.
-- ============================================================

CREATE TABLE sales (
    sale_id INTEGER PRIMARY KEY,
    sale_date DATE NOT NULL,
    customer_id INTEGER NOT NULL,
    product_id INTEGER NOT NULL,
    sales_rep_id INTEGER NOT NULL,
    quantity INTEGER NOT NULL,
    unit_price REAL NOT NULL,
    discount_pct REAL NOT NULL,

    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id),
    FOREIGN KEY (sales_rep_id) REFERENCES sales_reps(sales_rep_id)
);


-- ============================================================
-- Table: opportunities
-- Description:
-- Stores CRM pipeline opportunities. This table will allow
-- pipeline, win rate and sales performance analysis.
-- ============================================================

CREATE TABLE opportunities (
    opportunity_id INTEGER PRIMARY KEY,
    customer_id INTEGER NOT NULL,
    sales_rep_id INTEGER NOT NULL,
    product_id INTEGER NOT NULL,
    opportunity_date DATE NOT NULL,
    expected_close_date DATE NOT NULL,
    stage TEXT NOT NULL,
    status TEXT NOT NULL,
    estimated_value REAL NOT NULL,
    probability_pct REAL NOT NULL,

    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (sales_rep_id) REFERENCES sales_reps(sales_rep_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);