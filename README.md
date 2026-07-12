[![CI](https://github.com/Tabasiarash/sql-business-analytics-portfolio/actions/workflows/ci.yml/badge.svg)](https://github.com/Tabasiarash/sql-business-analytics-portfolio/actions/workflows/ci.yml)

# SQL Business Analytics Portfolio

**Status:** Active

20 PostgreSQL queries demonstrating intermediate-to-advanced SQL skills on the Olist e-commerce dataset.

## Features

- 20 queries across 5 technique categories:
  - **Revenue & Sales** — `DATE_TRUNC`, window `LAG`, running totals, `NULLIF`
  - **Customer Analysis** — CTE chaining, self-join cohort retention, `FILTER`/`HAVING`
  - **Product & Category** — `RANK() OVER (PARTITION BY …)`, top-N-per-group, cross-join benchmarks
  - **Delivery & Operations** — date arithmetic, `CORR`, conditional aggregation, multi-table joins
  - **Advanced Window Functions** — `LAG`/`LEAD` with trend flags, `FIRST_VALUE`/`LAST_VALUE`, windowed vs. overall `AVG`

## Architecture

```
sql-business-analytics-portfolio/
├── AGENTS.md
├── CHANGELOG.md
├── LICENSE
├── README.md
├── .env.example
├── queries/
│   ├── 01_revenue_and_sales.sql            # Q1–Q4
│   ├── 02_customer_analysis.sql            # Q5–Q7
│   ├── 03_product_and_category.sql         # Q8–Q11
│   ├── 04_delivery_and_operations.sql      # Q12–Q15
│   └── 05_advanced_window_functions.sql    # Q16–Q20
└── sample_outputs/
    └── README.md
```

## Requirements

- PostgreSQL 16
- [Olist e-commerce dataset](https://github.com/Tabasiarash/ecommerce-sales-intelligence) loaded into a database named `olist`

## Setup

```bash
git clone https://github.com/Tabasiarash/sql-business-analytics-portfolio.git
cd sql-business-analytics-portfolio

# Load the Olist dataset (see ecommerce-sales-intelligence repo)
# Then run any query file:
psql "postgresql://user:pass@host:5432/olist" -f queries/01_revenue_and_sales.sql
```

## Configuration

None. Pass your connection string directly to `psql` at runtime.

## Usage

```bash
psql "postgresql://user:pass@host:5432/olist" -f queries/01_revenue_and_sales.sql
psql "postgresql://user:pass@host:5432/olist" -f queries/02_customer_analysis.sql
psql "postgresql://user:pass@host:5432/olist" -f queries/03_product_and_category.sql
psql "postgresql://user:pass@host:5432/olist" -f queries/04_delivery_and_operations.sql
psql "postgresql://user:pass@host:5432/olist" -f queries/05_advanced_window_functions.sql
```

Each file is self-contained; queries are numbered sequentially across files.

## Development

To add a new query:

1. Pick the appropriate file (or create `06_<category>.sql`).
2. Follow existing conventions: uppercase SQL keywords, CTEs over subqueries, trailing commas, one `-- Q<N>: ` block per query.
3. Verify with `psql` against a local Olist database.
4. Commit with a conventional commit message.

## Known Limitations

- Requires a pre-loaded Olist database; no automated fixture or CI pipeline is provided.
- Sample outputs in `sample_outputs/` are static excerpts, not regenerated automatically.

## License

MIT — see [LICENSE](LICENSE).