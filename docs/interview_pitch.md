# Interview Pitch

## Project Name

Revenue & Margin Performance SQL Analysis

## Purpose of This Document

This document summarizes how to explain the project in a job interview. It is designed to connect the technical SQL work with business value, management reporting and commercial decision-making.

## Short Pitch

I built a SQL portfolio project focused on revenue, margin, pricing performance, customer profitability, sales representative performance and CRM pipeline analysis.

The project simulates a B2B company operating across several European markets. I designed a relational SQLite database, created realistic commercial data, wrote SQL queries to calculate business KPIs and generated executive-level insights for management reporting.

## Business Problem

The business problem was to help management understand:

* Which products and customers generate the most revenue
* Where the company is losing margin
* Which sales representatives apply excessive discounts
* Which customers should be prioritized
* Which products require pricing review
* Which CRM opportunities could drive future revenue

## Technical Approach

I started by defining the business questions before writing the queries.

Then I designed a relational data model with seven tables:

* `regions`
* `customers`
* `products`
* `sales_reps`
* `prices`
* `sales`
* `opportunities`

The `sales` table acts as the main fact table for historical commercial performance. The `opportunities` table adds a CRM pipeline perspective.

After creating and populating the database, I wrote SQL scripts for:

* Data quality checks
* Revenue analysis
* Margin analysis
* Pricing analysis
* Customer segmentation
* Sales representative performance
* CRM pipeline analysis
* Executive summary reporting

## SQL Skills Demonstrated

This project demonstrates practical SQL skills such as:

* Database schema design
* Primary keys and foreign keys
* Data insertion
* Data validation
* Joins
* Aggregations
* CASE WHEN logic
* Common Table Expressions
* Window functions
* Ranking
* Customer segmentation
* KPI calculation
* Management reporting queries

## Main KPIs Calculated

The main KPIs include:

* Total Revenue
* Total Cost
* Gross Profit
* Gross Margin %
* Average Discount %
* Pricing Leakage
* Revenue by Customer
* Revenue by Product
* Revenue by Region
* Revenue by Sales Representative
* Open Pipeline
* Weighted Pipeline
* Win Rate %

## Business Insights

The project shows that revenue alone is not enough to evaluate commercial performance.

A company may have customers, products or sales representatives generating strong sales volume but weak profitability due to discounting or low-margin products.

The analysis helps identify:

* Strategic accounts to protect
* High-revenue but low-margin customers
* Products below target margin
* Sales representatives with discount-heavy behavior
* CRM opportunities with strong expected value
* Pricing areas requiring management attention

## Why This Project Is Relevant

This project is relevant because it connects SQL with real business decision-making.

It is not only a technical exercise. It simulates the type of analysis needed in BI, pricing, revenue, CRM, commercial and sales operations roles.

## How I Would Explain It in an Interview

I would explain the project like this:

“I built a SQL-based commercial performance analysis for a simulated B2B company. The objective was to analyze revenue, margin, pricing, customer profitability, sales representative performance and CRM pipeline opportunities.

I designed the data model, created the database in SQLite and wrote SQL scripts to validate the data and calculate business KPIs. I used joins, aggregations, CTEs, CASE WHEN logic and window functions to answer management-level questions.

The main value of the project is that it identifies where the company generates revenue, where margin is being lost, which customers should be prioritized and which pricing actions could improve profitability.”

## Interview Talking Points

If asked about the project, I would highlight:

1. I started from business questions, not from random queries.
2. I designed a relational model to support management reporting.
3. I validated the data before performing the analysis.
4. I calculated KPIs relevant to commercial decision-making.
5. I used SQL to identify margin leakage and pricing opportunities.
6. I created customer segmentation with recommended actions.
7. I included CRM pipeline analysis to connect historical performance with future revenue potential.

## Possible Interview Questions

### Why did you choose this project?

Because it is aligned with BI, pricing, revenue, CRM and commercial analysis roles. It reflects the type of business questions management needs to answer in a real company.

### What was the most important business insight?

The most important insight is that revenue and profitability need to be analyzed together. High revenue does not always mean good commercial performance if discounts or costs reduce margin.

### What SQL concepts did you use?

I used joins, aggregations, CTEs, CASE WHEN logic, window functions, ranking, segmentation and KPI calculations.

### How could this project be improved?

The project could be improved by connecting the SQL outputs to Power BI, adding more historical periods, including sales targets and building a dashboard for executive reporting.

### How does this connect with your profile?

It connects directly with my experience in pricing, CRM, Excel, Power BI and commercial analysis. The project shows that I can use SQL to transform business data into management insights.
