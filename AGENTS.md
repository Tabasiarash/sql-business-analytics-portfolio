# AGENTS.md — SQL Business Analytics Portfolio

## What This Is

A pure-SQL portfolio repository with 20 PostgreSQL queries (no Python, no env vars, no deployment) demonstrating window functions, CTEs, cohort retention, and other intermediate-to-advanced techniques on the Olist e-commerce dataset.

## Architecture

```
sql-business-analytics-portfolio/
├── AGENTS.md                              # This file — agent context
├── CHANGELOG.md                           # Release history
├── LICENSE                                # MIT license
├── README.md                              # Project overview & usage
├── .env.example                           # Placeholder (no env vars needed)
├── queries/
│   ├── 01_revenue_and_sales.sql           # Q1–Q4
│   ├── 02_customer_analysis.sql           # Q5–Q7
│   ├── 03_product_and_category.sql        # Q8–Q11
│   ├── 04_delivery_and_operations.sql     # Q12–Q15
│   └── 05_advanced_window_functions.sql   # Q16–Q20
└── sample_outputs/
    └── README.md                          # Static result excerpts
```

## Conventions

- **Uppercase SQL keywords** — `SELECT`, `FROM`, `WHERE`, `JOIN`, `GROUP BY`, `ORDER BY`.
- **CTEs over subqueries** — Use `WITH ... AS (...)` instead of nested subqueries; every CTE has a descriptive alias.
- **Trailing commas** — Place the comma after the column, not before (trailing comma style).
- **One query per numbered block** — Each query is introduced with a `-- Q<N>: <business question>` comment block.
- **Window frames** — Explicit `ROWS UNBOUNDED PRECEDING` rather than relying on defaults.
- **NULLIF for division** — Always guard `NULLIF(denominator, 0)` to avoid division-by-zero.
- **Alias style** — Table aliases are short initials (`o`, `oi`, `p`, `c`, `fp`, `so`, `mr`).
- **Strong typing** — Explicit `::DATE`, `::NUMERIC` casts where implicit coercion is ambiguous.

## Current State

- **Built:** 20 queries across 5 query files (revenue/sales, customer analysis, product/category, delivery/operations, advanced window functions).
- **Partial:** No `pg_dump` fixture for CI; sample outputs are hand-crafted markdown tables.
- **Not started:** Automated testing framework; no CI pipeline.

## Workflow Policy

- **Commit style:** [Conventional Commits](https://www.conventionalcommits.org/) (`feat:`, `docs:`, `fix:`, `refactor:`).
- **Session policy:** Every editing session ends with `git commit` + `git push` to `origin master`.
