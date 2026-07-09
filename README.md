# SQL Business Analytics Portfolio

**Clean, well-commented SQL queries demonstrating intermediate-to-advanced PostgreSQL skills on a real e-commerce dataset.**

This repo is designed for recruiters and peer reviewers who want to assess SQL competence quickly. Every query answers a concrete business question; none are synthetic "write a query that does X" exercises.

## Context

The dataset is **Olist**, a Brazilian e-commerce marketplace with ~100k orders, ~3k sellers, and ~50k products across 27 states (Sep 2016–Oct 2018). The same data powers the [ecommerce-sales-intelligence](https://github.com/Tabasiarash/ecommerce-sales-intelligence) pipeline project — this repo is the pure-SQL companion.

## SQL Techniques Index

| File | Queries | Techniques Demonstrated |
|---|---|---|
| `01_revenue_and_sales.sql` | Q1–Q4 | `DATE_TRUNC`, window `LAG`, running total (`ROWS UNBOUNDED PRECEDING`), aggregation with `GROUP BY`, `NULLIF` for division safety |
| `02_customer_analysis.sql` | Q5–Q7 | CTE chaining, self-join for cohort retention, `FILTER` inside `COUNT`, subquery with `HAVING`, geographic aggregation |
| `03_product_and_category.sql` | Q8–Q11 | `RANK() OVER (PARTITION BY ...)`, CTE chaining for top-N-per-group, cross-join of aggregated CTEs for benchmark comparison, `FILTER` with ratio, statistical aggregation |
| `04_delivery_and_operations.sql` | Q12–Q15 | Date arithmetic (`EXTRACT(EPOCH ...)`), `CORR` for correlation, conditional aggregation, multi-table joins with `LEFT JOIN`, `HAVING` with count filter |
| `05_advanced_window_functions.sql` | Q16–Q20 | `LAG`/`LEAD` with trend flagging, running total with percentage-of-total, `RANK() OVER (PARTITION BY ...)`, `FIRST_VALUE`/`LAST_VALUE` with full window frame, windowed `AVG` vs. overall average |

## Example Query (Q8 — Top 3 products per category by revenue)

```sql
WITH product_revenue AS (
    SELECT
        p.product_category_name,
        p.product_id,
        ROUND(SUM(oi.price)::NUMERIC, 2) AS revenue
    FROM olist_products p
    JOIN olist_order_items oi ON p.product_id = oi.product_id
    JOIN olist_orders o ON oi.order_id = o.order_id
    WHERE o.order_status = 'delivered'
      AND p.product_category_name IS NOT NULL
    GROUP BY p.product_category_name, p.product_id
),
ranked AS (
    SELECT
        product_category_name,
        product_id,
        revenue,
        RANK() OVER (
            PARTITION BY product_category_name
            ORDER BY revenue DESC
        ) AS rank_in_category
    FROM product_revenue
)
SELECT *
FROM ranked
WHERE rank_in_category <= 3
ORDER BY product_category_name, rank_in_category;
```

## How to Run

```bash
# Requires PostgreSQL with the Olist dataset loaded.
# Connection string is the first line of each file — adjust to your setup.

psql "postgresql://user:pass@host:5432/olist" -f queries/01_revenue_and_sales.sql
psql "postgresql://user:pass@host:5432/olist" -f queries/02_customer_analysis.sql
# ... etc
```

To load the Olist dataset, see [ecommerce-sales-intelligence](https://github.com/Tabasiarash/ecommerce-sales-intelligence).

## Project Structure

```
sql-business-analytics-portfolio/
├── README.md
├── queries/
│   ├── 01_revenue_and_sales.sql         # 4 queries
│   ├── 02_customer_analysis.sql         # 3 queries
│   ├── 03_product_and_category.sql      # 4 queries
│   ├── 04_delivery_and_operations.sql   # 4 queries
│   └── 05_advanced_window_functions.sql # 5 queries
└── sample_outputs/                      # Result excerpts for quick inspection
```

## Tech Stack

PostgreSQL 16, no extensions beyond standard SQL.
