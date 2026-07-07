# Revenue & Margin Performance SQL Analysis

## Project Overview

This project is a SQL-based business analysis focused on revenue, gross margin, pricing performance, customer profitability, sales representative performance and CRM pipeline management.

The project simulates a B2B company operating across several European markets, with a special focus on Switzerland, France, Italy and Spain. The objective is to use SQL to identify revenue drivers, margin leakage, pricing issues, customer profitability patterns and commercial opportunities.

The database was built in SQLite and includes a relational model with customers, products, sales transactions, sales representatives, regions, historical prices and CRM opportunities.

## Business Context

The simulated company sells software, BI products, CRM solutions and commercial services to B2B customers across different European regions.

Management wants to understand:

* Which products and customers generate the most revenue.
* Where the company is losing gross margin.
* Which sales representatives apply excessive discounts.
* Which regions are commercially underperforming.
* Which customers should be prioritized.
* Which CRM opportunities could drive future revenue.
* Which pricing actions could improve profitability.

## Project Objectives

The main objectives of this project are:

1. Design a relational SQL database for commercial performance analysis.
2. Create a realistic simulated B2B dataset.
3. Use SQL to calculate revenue, gross profit and gross margin.
4. Analyze pricing and discounting behavior.
5. Identify margin leakage and low-margin products.
6. Segment customers based on revenue and profitability.
7. Evaluate sales representative and regional performance.
8. Analyze CRM pipeline opportunities.
9. Generate executive-level insights for management reporting.
10. Demonstrate SQL skills relevant to BI, pricing, revenue and business analysis roles.

## Database Engine

This project uses:

* SQLite
* sqlite3 command line
* SQL scripts
* CSV exports for selected outputs

## Database Schema

The database includes the following tables:

| Table           | Description                                          |
| --------------- | ---------------------------------------------------- |
| `regions`       | Stores geographic and market information             |
| `customers`     | Stores customer master data                          |
| `products`      | Stores product information, costs and target margins |
| `sales_reps`    | Stores sales representative and team information     |
| `prices`        | Stores product list prices and validity periods      |
| `sales`         | Stores transactional sales data                      |
| `opportunities` | Stores CRM pipeline opportunities                    |

## Data Model

The `sales` table acts as the main fact table of the project. It connects sales transactions with customers, products and sales representatives.

The model also includes regional information, historical list prices and CRM opportunities. This allows the analysis of both historical commercial performance and future pipeline potential.

Main analytical areas:

* Revenue analysis
* Margin analysis
* Pricing performance
* Discount control
* Customer profitability
* Product profitability
* Sales representative performance
* Regional performance
* CRM pipeline analysis
* Executive management reporting

## Repository Structure

```text
sql-revenue-margin-analysis/
│
├── README.md
│
├── sql/
│   ├── 01_create_tables.sql
│   ├── 02_insert_data.sql
│   ├── 03_data_quality_checks.sql
│   ├── 04_revenue_analysis.sql
│   ├── 05_margin_analysis.sql
│   ├── 06_pricing_analysis.sql
│   ├── 07_customer_segmentation.sql
│   ├── 08_sales_rep_performance.sql
│   ├── 09_crm_pipeline_analysis.sql
│   └── 10_executive_summary_queries.sql
│
├── outputs/
│   ├── kpi_summary.csv
│   ├── top_customers.csv
│   ├── low_margin_products.csv
│   ├── pricing_opportunities.csv
│   ├── customer_segments.csv
│   ├── sales_rep_performance.csv
│   └── crm_pipeline_summary.csv
│
├── screenshots/
│   ├── 01_project_structure.png
│   ├── 02_sqlite_tables.png
│   ├── 03_data_quality_checks.png
│   ├── 04_executive_kpis.png
│   ├── 05_customer_segmentation.png
│   └── 06_pricing_opportunities.png
│
└── docs/
    ├── business_questions.md
    ├── data_model.md
    ├── executive_summary.md
    └── interview_pitch.md
```

## SQL Scripts

| Script                             | Purpose                                                  |
| ---------------------------------- | -------------------------------------------------------- |
| `01_create_tables.sql`             | Creates the database schema                              |
| `02_insert_data.sql`               | Inserts simulated business data                          |
| `03_data_quality_checks.sql`       | Validates row counts, relationships and data consistency |
| `04_revenue_analysis.sql`          | Analyzes revenue performance                             |
| `05_margin_analysis.sql`           | Analyzes gross margin and profitability                  |
| `06_pricing_analysis.sql`          | Analyzes discounting and pricing leakage                 |
| `07_customer_segmentation.sql`     | Segments customers by revenue and margin                 |
| `08_sales_rep_performance.sql`     | Analyzes sales representative performance                |
| `09_crm_pipeline_analysis.sql`     | Analyzes CRM pipeline and opportunities                  |
| `10_executive_summary_queries.sql` | Produces final management reporting queries              |

## Key Business Questions

This project answers questions such as:

1. What is the total revenue generated by the company?
2. What is the total gross profit and gross margin percentage?
3. Which products generate the highest revenue?
4. Which products have the lowest gross margin?
5. Which customers are the most profitable?
6. Which customers generate high revenue but low margin?
7. Which regions contribute most to revenue and profit?
8. Which sales representatives generate the most profitable sales?
9. Which sales representatives apply the highest average discounts?
10. Where is discounting reducing profitability?
11. Which products are sold below their target margin?
12. Which customers should be prioritized by the sales team?
13. What is the open CRM pipeline value?
14. What is the weighted pipeline value?
15. Which opportunities should management focus on?

## Key KPIs

The analysis includes the following KPIs:

| KPI                   | Description                                                              |
| --------------------- | ------------------------------------------------------------------------ |
| Total Revenue         | Net sales generated after discount                                       |
| Total Cost            | Product cost based on quantity sold                                      |
| Gross Profit          | Revenue minus total cost                                                 |
| Gross Margin %        | Gross profit divided by revenue                                          |
| Average Discount %    | Average discount applied to sales                                        |
| Average Selling Price | Revenue divided by units sold                                            |
| Revenue by Customer   | Total revenue generated by each customer                                 |
| Revenue by Product    | Total revenue generated by each product                                  |
| Revenue by Region     | Total revenue generated by each region                                   |
| Revenue by Sales Rep  | Total revenue generated by each sales representative                     |
| Product Margin Gap    | Difference between actual margin and target margin                       |
| Pricing Leakage       | Difference between theoretical list price revenue and actual net revenue |
| Open Pipeline         | Total value of open CRM opportunities                                    |
| Weighted Pipeline     | Pipeline value adjusted by probability of closing                        |

## KPI Definitions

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

### Weighted Pipeline

```sql
estimated_value * probability_pct
```

## SQL Concepts Used

This project demonstrates the use of:

* Table creation
* Primary keys
* Foreign keys
* Data insertion
* Data quality checks
* Joins
* Aggregations
* CASE WHEN
* Common Table Expressions
* Window functions
* Ranking
* Customer segmentation
* Margin analysis
* Pricing analysis
* Pipeline analysis
* Management reporting queries

## How to Run the Project

From the project root folder, run the following commands:

```bash
sqlite3 revenue_margin_analysis.db < sql/01_create_tables.sql
sqlite3 revenue_margin_analysis.db < sql/02_insert_data.sql
sqlite3 revenue_margin_analysis.db < sql/03_data_quality_checks.sql
sqlite3 revenue_margin_analysis.db < sql/04_revenue_analysis.sql
sqlite3 revenue_margin_analysis.db < sql/05_margin_analysis.sql
sqlite3 revenue_margin_analysis.db < sql/06_pricing_analysis.sql
sqlite3 revenue_margin_analysis.db < sql/07_customer_segmentation.sql
sqlite3 revenue_margin_analysis.db < sql/08_sales_rep_performance.sql
sqlite3 revenue_margin_analysis.db < sql/09_crm_pipeline_analysis.sql
sqlite3 revenue_margin_analysis.db < sql/10_executive_summary_queries.sql
```

To open the database:

```bash
sqlite3 revenue_margin_analysis.db
```

To list the tables:

```sql
.tables
```

To improve readability in the SQLite command line:

```sql
.headers on
.mode column
```

## Expected Dataset Size

| Table           | Expected Rows |
| --------------- | ------------: |
| `regions`       |             6 |
| `customers`     |            12 |
| `products`      |            10 |
| `sales_reps`    |             6 |
| `prices`        |            20 |
| `sales`         |            40 |
| `opportunities` |            12 |

## Outputs

The project exports selected final results to CSV files:

| Output                      | Description                                     |
| --------------------------- | ----------------------------------------------- |
| `kpi_summary.csv`           | Executive KPI summary                           |
| `top_customers.csv`         | Top customers by revenue and profitability      |
| `low_margin_products.csv`   | Products below target margin                    |
| `pricing_opportunities.csv` | Pricing leakage and discount opportunities      |
| `customer_segments.csv`     | Customer segmentation and recommended actions   |
| `sales_rep_performance.csv` | Sales representative performance classification |
| `crm_pipeline_summary.csv`  | Open and weighted CRM pipeline summary          |

## Screenshots

The `screenshots` folder includes evidence of the project structure, SQLite tables, data quality checks and selected analytical outputs.

| Screenshot                     | Description                        |
| ------------------------------ | ---------------------------------- |
| `01_project_structure.png`     | Final repository structure         |
| `02_sqlite_tables.png`         | SQLite tables created successfully |
| `03_data_quality_checks.png`   | Data quality validation results    |
| `04_executive_kpis.png`        | Executive KPI summary              |
| `05_customer_segmentation.png` | Customer segmentation output       |
| `06_pricing_opportunities.png` | Pricing leakage analysis           |

## Key Findings

The analysis highlights that revenue performance should not be evaluated in isolation. A customer, product or sales representative may generate strong revenue while still creating margin pressure through discounts or unfavorable product mix.

The project identifies:

* Customers requiring pricing review.
* Products below target margin.
* Pricing leakage caused by discounts.
* Sales representatives with discount-heavy behavior.
* Strategic customers that should be protected.
* CRM opportunities with high expected value.

## Executive Recommendations

Management should consider the following actions:

1. Review products with actual margin below target margin.
2. Investigate high-revenue customers with low gross margin.
3. Monitor sales representatives with above-average discount levels.
4. Prioritize high-revenue and high-margin customers as strategic accounts.
5. Explore upsell opportunities in low-revenue but high-margin customers.
6. Review pricing conditions where pricing leakage is highest.
7. Focus CRM follow-up on high-value opportunities with strong closing probability.
8. Use weighted pipeline instead of total pipeline value for more realistic forecasting.

## Business Value

The project demonstrates how SQL can be used to support commercial decision-making by connecting sales, pricing, product, customer, regional and CRM data.

The final analysis helps management identify:

* Where the company generates revenue.
* Where profitability is created or lost.
* Which customers should be prioritized.
* Which products require pricing review.
* Which sales representatives need discount control.
* Which opportunities may drive future revenue.

## Target Roles

This project is designed for Business + Data roles such as:

* BI Analyst
* Business Analyst
* Pricing Analyst
* Revenue Analyst
* CRM Analyst
* Commercial Analyst
* Sales Operations Analyst
* Management Reporting Analyst

## Author

Iñigo Serrano
