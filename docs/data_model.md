# Data Model Documentation

## Project

Revenue & Margin Performance SQL Analysis

## Purpose

This document describes the relational data model used in the project. The database simulates a B2B commercial environment designed to analyze revenue, gross margin, pricing performance, customer profitability, sales representative performance and CRM pipeline opportunities.

## Database Engine

SQLite

## Main Tables

The database contains seven main tables:

* `regions`
* `customers`
* `products`
* `sales_reps`
* `prices`
* `sales`
* `opportunities`

## Table Descriptions

### regions

The `regions` table stores geographic and market information.

| Column      | Description                               |
| ----------- | ----------------------------------------- |
| region_id   | Unique region identifier                  |
| region_name | Commercial region name                    |
| country     | Country where the region is located       |
| market_type | Type of market: Premium, Mature or Growth |

### customers

The `customers` table stores customer master data.

| Column           | Description                         |
| ---------------- | ----------------------------------- |
| customer_id      | Unique customer identifier          |
| customer_name    | Customer name                       |
| industry         | Customer industry                   |
| country          | Customer country                    |
| region_id        | Foreign key linked to `regions`     |
| customer_segment | Customer size segment               |
| signup_date      | Date when the customer was acquired |

### products

The `products` table stores product master data.

| Column            | Description                    |
| ----------------- | ------------------------------ |
| product_id        | Unique product identifier      |
| product_name      | Product name                   |
| category          | Product category               |
| standard_cost     | Internal product cost          |
| target_margin_pct | Target gross margin percentage |

### sales_reps

The `sales_reps` table stores sales representative information.

| Column         | Description                            |
| -------------- | -------------------------------------- |
| sales_rep_id   | Unique sales representative identifier |
| sales_rep_name | Sales representative name              |
| team           | Sales team                             |
| region_id      | Foreign key linked to `regions`        |
| hire_date      | Sales representative hire date         |

### prices

The `prices` table stores historical product list prices by validity period.

| Column     | Description                      |
| ---------- | -------------------------------- |
| price_id   | Unique price identifier          |
| product_id | Foreign key linked to `products` |
| valid_from | Price validity start date        |
| valid_to   | Price validity end date          |
| list_price | Official list price              |

### sales

The `sales` table is the main fact table of the project. It stores transactional sales data.

| Column       | Description                         |
| ------------ | ----------------------------------- |
| sale_id      | Unique sales transaction identifier |
| sale_date    | Date of the sale                    |
| customer_id  | Foreign key linked to `customers`   |
| product_id   | Foreign key linked to `products`    |
| sales_rep_id | Foreign key linked to `sales_reps`  |
| quantity     | Units sold                          |
| unit_price   | Selling price before discount       |
| discount_pct | Discount percentage applied         |

### opportunities

The `opportunities` table stores CRM pipeline data.

| Column              | Description                            |
| ------------------- | -------------------------------------- |
| opportunity_id      | Unique opportunity identifier          |
| customer_id         | Foreign key linked to `customers`      |
| sales_rep_id        | Foreign key linked to `sales_reps`     |
| product_id          | Foreign key linked to `products`       |
| opportunity_date    | Date when the opportunity was created  |
| expected_close_date | Expected closing date                  |
| stage               | Current pipeline stage                 |
| status              | Opportunity status: Open, Won or Lost  |
| estimated_value     | Estimated opportunity value            |
| probability_pct     | Probability of closing the opportunity |

## Relationships

The model uses the following relationships:

| From Table    | Key          | To Table   | Key          |
| ------------- | ------------ | ---------- | ------------ |
| customers     | region_id    | regions    | region_id    |
| sales_reps    | region_id    | regions    | region_id    |
| sales         | customer_id  | customers  | customer_id  |
| sales         | product_id   | products   | product_id   |
| sales         | sales_rep_id | sales_reps | sales_rep_id |
| prices        | product_id   | products   | product_id   |
| opportunities | customer_id  | customers  | customer_id  |
| opportunities | product_id   | products   | product_id   |
| opportunities | sales_rep_id | sales_reps | sales_rep_id |

## Analytical Logic

The model is designed around two analytical areas:

### 1. Historical Sales Performance

The `sales` table is used to analyze:

* Revenue
* Gross profit
* Gross margin
* Discounting
* Product performance
* Customer profitability
* Regional performance
* Sales representative performance

### 2. Future Commercial Pipeline

The `opportunities` table is used to analyze:

* Open pipeline
* Weighted pipeline
* Win rate
* Pipeline by stage
* Pipeline by sales representative
* Expected future revenue

## Key KPI Definitions

### Net Revenue

```sql
quantity * unit_price * (1 - discount_pct)
```

### Total Cost

```sql
quantity * standard_cost
```

### Gross Profit

```sql
net_revenue - total_cost
```

### Gross Margin %

```sql
gross_profit / net_revenue
```

### Average Discount %

```sql
AVG(discount_pct)
```

### Estimated Discount Value

```sql
quantity * unit_price * discount_pct
```

### Pricing Leakage

```sql
theoretical_revenue_at_list_price - actual_net_revenue
```

### Weighted Pipeline

```sql
estimated_value * probability_pct
```

### Win Rate %

```sql
won_opportunities / closed_opportunities
```

## Business Use Cases

This data model supports the following business use cases:

* Management reporting
* Revenue analysis
* Margin analysis
* Pricing performance analysis
* Discount control
* Product profitability analysis
* Customer segmentation
* Sales representative performance analysis
* Regional performance analysis
* CRM pipeline analysis
* Executive decision-making

## Data Quality Considerations

Before performing the analysis, the project validates:

* Row count by table
* Missing customer references in sales
* Missing product references in sales
* Missing sales representative references in sales
* Missing region references in customers and sales representatives
* Missing references in CRM opportunities
* Invalid quantities
* Invalid unit prices
* Invalid discounts
* Invalid product costs
* Invalid target margin percentages
* Invalid opportunity probabilities

These checks are included in:

```text
sql/03_data_quality_checks.sql
```

## Model Design Rationale

The model was designed to reflect a realistic B2B commercial environment where management needs to connect sales, pricing, customer, product, regional and CRM pipeline data.

The `sales` table provides historical transactional performance, while the `opportunities` table adds a forward-looking CRM perspective. This combination allows the project to analyze both past commercial results and future revenue potential.

## Target Analytical Outcomes

The final analysis should help answer the following management questions:

* Which customers generate the most revenue and profit?
* Which products are below their target margin?
* Where is discounting reducing profitability?
* Which sales representatives generate revenue efficiently?
* Which regions are underperforming?
* Which customers should be prioritized?
* Which CRM opportunities have the highest expected value?
* Which pricing actions could improve profitability?
