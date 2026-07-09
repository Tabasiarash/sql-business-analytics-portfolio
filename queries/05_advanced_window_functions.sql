-- ============================================================
-- 05_advanced_window_functions.sql
-- Business questions that specifically demonstrate advanced SQL
-- window function skills: LAG/LEAD, RANK/DENSE_RANK, running
-- totals, partitioned aggregates, first/last value
-- ============================================================

-- ------------------------------------------------------------------
-- Q16: Month-over-month revenue growth with LAG and LEAD
--      Shows both previous and next month for context.
--      If a month's growth rate is negative, flag it.
-- ------------------------------------------------------------------
WITH monthly AS (
    SELECT
        DATE_TRUNC('month', o.order_purchase_timestamp)::DATE AS month,
        ROUND(SUM(oi.price)::NUMERIC, 2) AS revenue,
        COUNT(DISTINCT o.order_id) AS orders
    FROM olist_orders o
    JOIN olist_order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY month
)
SELECT
    month,
    revenue,
    orders,
    LAG(revenue) OVER (ORDER BY month) AS prev_month_revenue,
    LEAD(revenue) OVER (ORDER BY month) AS next_month_revenue,
    ROUND(
        100.0 * (revenue - LAG(revenue) OVER (ORDER BY month))
        / NULLIF(LAG(revenue) OVER (ORDER BY month), 0),
        2
    ) AS mom_growth_pct,
    CASE
        WHEN revenue < LAG(revenue) OVER (ORDER BY month)
        THEN 'DECLINE'
        ELSE 'GROWTH'
    END AS trend
FROM monthly
ORDER BY month;

-- ------------------------------------------------------------------
-- Q17: Running cumulative revenue total per month
--      Uses a window frame specification to build the running total.
-- ------------------------------------------------------------------
WITH monthly AS (
    SELECT
        DATE_TRUNC('month', o.order_purchase_timestamp)::DATE AS month,
        ROUND(SUM(oi.price)::NUMERIC, 2) AS revenue
    FROM olist_orders o
    JOIN olist_order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY month
)
SELECT
    month,
    revenue,
    ROUND(
        SUM(revenue) OVER (ORDER BY month ROWS UNBOUNDED PRECEDING),
        2
    ) AS running_total_revenue,
    ROUND(
        100.0 * revenue / SUM(revenue) OVER (ORDER BY month ROWS UNBOUNDED PRECEDING),
        2
    ) AS pct_of_total_so_far
FROM monthly
ORDER BY month;

-- ------------------------------------------------------------------
-- Q18: Top 3 sellers per state by total revenue (window function ranking)
--      Demonstrates RANK() with PARTITION BY, then filtering the rank.
-- ------------------------------------------------------------------
WITH seller_revenue AS (
    SELECT
        s.seller_state,
        s.seller_id,
        ROUND(SUM(oi.price)::NUMERIC, 2) AS revenue,
        COUNT(DISTINCT oi.order_id) AS orders
    FROM olist_sellers s
    JOIN olist_order_items oi ON s.seller_id = oi.seller_id
    JOIN olist_orders o ON oi.order_id = o.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY s.seller_state, s.seller_id
),
ranked AS (
    SELECT
        seller_state,
        seller_id,
        revenue,
        orders,
        RANK() OVER (
            PARTITION BY seller_state
            ORDER BY revenue DESC
        ) AS rank_in_state
    FROM seller_revenue
)
SELECT
    seller_state,
    rank_in_state,
    seller_id,
    revenue,
    orders
FROM ranked
WHERE rank_in_state <= 3
ORDER BY seller_state, rank_in_state;

-- ------------------------------------------------------------------
-- Q19: Customer order recency — use FIRST_VALUE and LAST_VALUE to
--      find each customer's first and last order dates, with
--      the time span between them.
-- ------------------------------------------------------------------
WITH customer_orders AS (
    SELECT
        c.customer_unique_id,
        o.order_id,
        o.order_purchase_timestamp,
        FIRST_VALUE(o.order_purchase_timestamp) OVER (
            PARTITION BY c.customer_unique_id
            ORDER BY o.order_purchase_timestamp
            ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
        ) AS first_order_date,
        LAST_VALUE(o.order_purchase_timestamp) OVER (
            PARTITION BY c.customer_unique_id
            ORDER BY o.order_purchase_timestamp
            ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
        ) AS last_order_date,
        ROW_NUMBER() OVER (
            PARTITION BY c.customer_unique_id
            ORDER BY o.order_purchase_timestamp
        ) AS order_sequence
    FROM olist_customers c
    JOIN olist_orders o ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
)
SELECT
    customer_unique_id,
    first_order_date,
    last_order_date,
    (last_order_date - first_order_date) AS customer_lifespan_days,
    MAX(order_sequence) AS total_orders
FROM customer_orders
GROUP BY customer_unique_id, first_order_date, last_order_date
HAVING MAX(order_sequence) > 1
ORDER BY customer_lifespan_days DESC
LIMIT 20;

-- ------------------------------------------------------------------
-- Q20: For each category, show each month's revenue alongside the
--      category's overall average and the difference from it.
--      Demonstrates both a window aggregate and a non-window aggregate
--      in the same query.
-- ------------------------------------------------------------------
WITH category_monthly AS (
    SELECT
        p.product_category_name,
        DATE_TRUNC('month', o.order_purchase_timestamp)::DATE AS month,
        ROUND(SUM(oi.price)::NUMERIC, 2) AS revenue
    FROM olist_products p
    JOIN olist_order_items oi ON p.product_id = oi.product_id
    JOIN olist_orders o ON oi.order_id = o.order_id
    WHERE o.order_status = 'delivered'
      AND p.product_category_name IS NOT NULL
    GROUP BY p.product_category_name, month
)
SELECT
    product_category_name,
    month,
    revenue,
    ROUND(AVG(revenue) OVER (
        PARTITION BY product_category_name
    ), 2) AS category_avg_monthly_revenue,
    ROUND(revenue - AVG(revenue) OVER (
        PARTITION BY product_category_name
    ), 2) AS difference_from_avg,
    ROUND(
        100.0 * (revenue - AVG(revenue) OVER (
            PARTITION BY product_category_name
        )) / NULLIF(AVG(revenue) OVER (
            PARTITION BY product_category_name
        ), 0),
        2
    ) AS pct_above_category_avg
FROM category_monthly
ORDER BY product_category_name, month;
