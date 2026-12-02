# Customer Acquisition & Revenue Analysis — SQL Portfolio Project

## Project Overview

This project analyzes customer acquisition channels for a sample e-commerce dataset using SQL and SQLite.

The goal is to understand which channels bring the largest customer volume, the highest revenue, stronger repeat purchase behavior, and better revenue per customer.

> Note: the dataset does not include marketing spend, so this project does not calculate real CAC. Instead, it uses revenue per customer as a simple LTV proxy.

---

## Business Question

**Which acquisition channels bring the most valuable customers?**

Additional questions:
- Which channel brings the most customers?
- Which channel generates the most revenue?
- Which channel has the highest revenue per customer?
- Which channel has the strongest repeat purchase behavior?
- Are there differences in order status quality by channel?

---

## Tools

- SQL
- SQLite
- DBeaver
- CSV data import
- GitHub for project publication

---

## Dataset

The project uses two CSV files:

| File | Description |
|---|---|
| `customers.csv` | Customer profile data: user ID, gender, age, city, acquisition channel, registration date |
| `orders.csv` | Order data: order ID, order date, purchase amount, order channel, payment method, delivery days, order status |

The SQLite database contains two main tables:

- `customers`
- `orders`

---

## Repository Structure

```text
customer-acquisition-sql-analysis/
│
├── README.md
├── data/
│   ├── customers.csv
│   └── orders.csv
│
├── database/
│   └── store_database.sqlite
│
└── sql/
    ├── 01_create_database.sql
    └── 02_analysis_queries.sql
```

---

## Analysis Steps

1. Checked data volume, date range and revenue totals.
2. Created a SQLite database with `customers` and `orders` tables.
3. Joined customer and order data by `user_id`.
4. Calculated customer count, orders, revenue and average order value by acquisition channel.
5. Calculated revenue per customer as a simple LTV proxy.
6. Analyzed repeat purchase behavior by acquisition channel.
7. Checked monthly acquisition and revenue trends.
8. Compared order status quality across acquisition channels.

---

## Key SQL Topics Used

- `SELECT`, `WHERE`, `GROUP BY`, `ORDER BY`
- `JOIN`
- `CASE WHEN`
- Aggregations: `COUNT`, `SUM`, `AVG`
- CTEs: `WITH`
- Date functions: `strftime`
- Window functions: `RANK() OVER`

---

## Key Insights

Based on the current dataset:

- **Instagram** brought the largest number of customers and generated the highest total revenue.
- **Email** had the highest revenue per customer and the highest average orders per customer.
- **Google Ads** had the highest repeat customer rate.
- **Unknown** was the weakest channel by customer volume and revenue per customer.
- Most channels had a high delivered order rate, so channel performance differences are more related to customer volume and value than to order delivery quality.

---

## Recommendations / Next Steps

- Investigate why Email customers show strong revenue per customer despite lower total customer volume.
- Analyze whether Instagram can maintain high revenue if acquisition volume changes.
- Reduce the share of `Unknown` acquisition source by improving tracking quality.
- Add marketing spend data to calculate real CAC and LTV/CAC ratio.
- Extend the analysis with cohort retention by acquisition channel.

---

## Files

- `sql/01_create_database.sql` — script to create database tables
- `sql/02_analysis_queries.sql` — SQL queries for portfolio analysis
- `data/customers.csv` — customer data
- `data/orders.csv` — order data
- `database/store_database.sqlite` — ready-to-use SQLite database
