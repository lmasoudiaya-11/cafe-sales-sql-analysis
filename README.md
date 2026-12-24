# cafe-sales-sql-analysis
End-to-end SQL Data Cleaning and Exploratory Data Analysis on 10,000 cafe transactions using MySQL.

## ☕ Cafe Sales Data Cleaning & Exploratory Data Analysis (MySQL)


Project Overview

This end-to-end SQL portfolio project transforms a messy dataset of 10,000 cafe transactions (dirty_cafe_sales.csv) into a clean, analysis-ready table and answers 8 core business questions covering revenue, product performance, sales channels, payment methods, and staffing trends.
• Tools Used: MySQL 8.0+, MySQL Workbench
• SQL Techniques: Common Table Expressions (CTEs), Window Functions (SUM() OVER, RANK(), DENSE_RANK(), ROW_NUMBER()), Self Joins, String & Date Parsing (STR_TO_DATE, SUBSTRING, DAYNAME), DDL Schema Management (ALTER TABLE), and Aggregations.


- **Data Source:** [Cafe Sales - Dirty Data for Cleaning Training (Kaggle)](https://www.kaggle.com/datasets/ahmedmohamed2003/cafe-sales-dirty-data-for-cleaning-training)


## 📂 Repository Structure
```text
├── 01_data_cleaning.sql          # Full SQL data cleaning & standardization script
├── 02_exploratory_analysis.sql   # 8 business EDA queries & insights
├── dirty_cafe_sales.csv          # Original raw dataset (10,000 rows)
└── README.md                     # Project documentation & key findings
```


## 🧹 Data Cleaning Workflow (01_data_cleaning.sql)

To protect the integrity of the raw table (dirty_cafe_sales), all transformations were performed on a staging copy (dirty_cafe_sales1).
#### 1. Staging & Duplicate Audit:
	• Cloned the raw schema and records into dirty_cafe_sales1.
	• Checked for exact duplicate rows across all 8 columns using ROW_NUMBER() OVER(PARTITION BY ...).
#### 2. Standardizing Missing & Invalid Values:
	• Converted placeholder error strings ('ERROR', 'UNKNOWN') and empty strings ('') across Item, Payment Method, Location, Total Spent, and Transaction Date into true SQL NULL values so aggregations and GROUP BY clauses behave accurately.
#### 3. Mathematical & Logical Data Imputation:
	• Recovered Missing Totals: Calculated Total Spent = Quantity * Price Per Unit for rows with missing totals.
	• Recovered Missing Menu Items (Self Join): Backfilled missing Item names using a Self Join on Price Per Unit strictly for items with unique price points:
		• $1.00 → Cookie | $1.50 → Tea | $2.00 → Coffee | $5.00 → Salad
	• Preserved Data Integrity: Intentionally left missing Item values at $3.00 (Cake vs. Juice) and $4.00 (Sandwich vs. Smoothie) as NULL, as well as unrecoverable Location, Payment Method, and Transaction Date fields, to avoid introducing artificial bias into product or channel rankings.
#### 4. Data Type Enforcement:
	• Parsed text dates using STR_TO_DATE(Transaction Date, '%Y-%m-%d') and enforced proper column data types via ALTER TABLE ... MODIFY COLUMN (DECIMAL(10,2) for currency columns and DATE for transaction dates).


## Exploratory Data Analysis & Business Insights (`02_exploratory_analysis.sql`)

| # | Business Question | Key SQL Concepts Used |
| :--- | :--- | :--- |
| **1** | Overall revenue, valid transaction volume, units sold, and Average Order Value (AOV) | `SUM()`, `COUNT()`, `AVG()` |
| **2** | Menu item ranking by units sold, revenue, and percentage share of total revenue | `GROUP BY`, Window Function `SUM(SUM()) OVER()`, `ROUND()` |
| **3** | Channel performance comparison (`In-store` vs. `Takeaway`) | `GROUP BY`, `COUNT()`, `AVG()` |
| **4** | Payment method popularity and impact on Average Order Value | `GROUP BY`, `AVG()` |
| **5** | Month-by-month revenue trend (`YYYY-MM`) with cumulative rolling revenue | CTE (`WITH`), `SUBSTRING()`, `SUM() OVER(ORDER BY ...)` |
| **6** | Top 3 highest-revenue months vs. 3 slowest months | CTE, `RANK() OVER()` |
| **7** | Day-of-week order volume and revenue for barista staffing optimization | `DAYNAME()`, `GROUP BY`, `ORDER BY` |
| **8** | #1 top-selling menu item per month | CTE, `DENSE_RANK() OVER(PARTITION BY ...)` |

## Key Takeaways

• Overall Performance: Generated $80,478.50 across 9,006 valid transactions (27,230 total units sold), with an Average Order Value of $8.94.

• Top Menu Driver: Salad led total revenue at $17,270.00 (21.46% of overall sales), while Coffee led in total units sold (3,523 units).

• Channel & Payment Split: In-store accounted for 2,731 orders and $24,598.00 in revenue, while Digital Wallet was the most frequently used payment option.

• Peak Staffing & Seasonality: Monday recorded the highest order volume (3,797 units), and 2023-06 generated the highest monthly revenue at $6,678.00.

## How to Reproduce
```
1. Create a schema in MySQL Workbench (CREATE DATABASE cafe_sales_project;).
2. Import dirty_cafe_sales.csv as dirty_cafe_sales using the Table Data Import Wizard.
3. Run 01_data_cleaning.sql to generate the cleaned dirty_cafe_sales1 table.
4. Run 02_exploratory_analysis.sql to reproduce all business metrics and rankings.
```
