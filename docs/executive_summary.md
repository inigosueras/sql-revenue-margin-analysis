# Executive Summary

## Project

Revenue & Margin Performance SQL Analysis

## Objective

The objective of this project is to analyze the commercial performance of a simulated B2B company using SQL.

The analysis focuses on revenue, gross margin, pricing performance, customer profitability, sales representative performance and CRM pipeline opportunities.

## Business Context

The company operates across several European markets, including Switzerland, France, Italy and Spain. It sells software, BI products, CRM solutions and commercial services to B2B customers.

Management needs to understand where revenue is generated, where profitability is lost, which customers and products should be prioritized, and which pricing actions could improve margin performance.

## Data Model

The analysis is based on a relational SQLite database with seven tables:

* `regions`
* `customers`
* `products`
* `sales_reps`
* `prices`
* `sales`
* `opportunities`

The `sales` table is the main fact table for historical performance. The `opportunities` table adds a CRM pipeline view for future commercial potential.

## Main KPIs

The project calculates the following KPIs:

* Total Revenue
* Total Cost
* Gross Profit
* Gross Margin %
* Average Discount %
* Active Customers
* Products Sold
* Active Sales Representatives
* Pricing Leakage
* Open Pipeline
* Weighted Pipeline

## Key Analytical Areas

### Revenue Analysis

Revenue was analyzed by month, product, customer, region and sales representative.

The objective was to identify the main revenue drivers and understand whether performance was concentrated in specific customers, products or markets.

### Margin Analysis

Gross profit and gross margin were analyzed at company, product, customer and regional level.

The objective was to identify products or customer groups generating revenue but creating margin pressure.

### Pricing Performance

Pricing performance was analyzed through average discounts, estimated discount value and pricing leakage.

The objective was to identify where discounts reduce profitability and which products may require pricing review.

### Customer Segmentation

Customers were segmented based on revenue and margin performance.

The segmentation logic classified customers into:

* High Revenue / High Margin
* High Revenue / Low Margin
* Low Revenue / High Margin
* Low Revenue / Low Margin

Each segment was linked to a recommended commercial action.

### Sales Representative Performance

Sales representatives were analyzed based on revenue, gross profit, gross margin and average discount.

The objective was to identify high performers, discount-heavy sellers and sales representatives requiring commercial review.

### CRM Pipeline Analysis

Open opportunities were analyzed by value, probability, expected closing date, customer, product and sales representative.

Weighted pipeline was calculated to estimate future revenue potential based on opportunity probability.

## Executive Findings

The analysis highlights several management-relevant findings:

1. Revenue performance should not be evaluated alone. Some customers or products may generate significant revenue while reducing overall margin.
2. Pricing leakage is a key risk area because discounting can create a gap between theoretical revenue at list price and actual net revenue.
3. Customer segmentation helps prioritize commercial action by separating strategic accounts from accounts requiring pricing review.
4. Sales representative performance should be evaluated using both revenue and profitability, not only sales volume.
5. CRM pipeline analysis provides a forward-looking view of potential future revenue and helps management prioritize high-value opportunities.

## Executive Recommendations

Based on the analysis, management should consider the following actions:

1. Review products with actual margin below target margin.
2. Investigate high-revenue customers with low gross margin.
3. Monitor sales representatives with above-average discount levels.
4. Prioritize high-revenue and high-margin customers as strategic accounts.
5. Explore upsell opportunities in low-revenue but high-margin customers.
6. Review pricing conditions where pricing leakage is highest.
7. Focus CRM follow-up on high-value opportunities with strong closing probability.
8. Use weighted pipeline instead of total pipeline value for more realistic forecasting.

## Business Value

This project demonstrates how SQL can support commercial decision-making by connecting sales, pricing, customer, product, regional and CRM data.

The final output provides management with a structured view of:

* Where the company generates revenue
* Where profitability is created or lost
* Which customers should be prioritized
* Which products require pricing review
* Which sales representatives need discount control
* Which opportunities may drive future revenue

## Target Audience

This analysis is relevant for:

* BI Managers
* Sales Directors
* Pricing Managers
* Revenue Managers
* Commercial Directors
* CRM Managers
* Business Analysts
* Sales Operations teams
