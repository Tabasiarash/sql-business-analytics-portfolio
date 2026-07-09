-- ============================================================
-- 01_revenue_and_sales.sql
-- Business questions about revenue, sales trends, and payments
-- Techniques: aggregations, date functions, window functions (LAG, running total)
-- ============================================================

-- ------------------------------------------------------------------
-- Q1: What is the month-over-month revenue growth rate?
--     Uses LAG to get previous month's revenue and computes % change.
-- ------------------------------------------------------------------
WITH monthly_revenue AS (
    SELECT
        DATE_TRUNC('month', o.order_purchase_timestamp)::DATE AS month,
        ROUND(SUM(oi.price)::NUMERIC, 2) AS revenue
    FROM olist_orders o
    JOIN olist_order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status NOT IN ('canceled', 'unavailable')
    GROUP BY month
)
SELECT
    month,
    revenue,
    LAG(revenue) OVER (ORDER BY month) AS prev_month_revenue,
    ROUND(
        100.0 * (revenue - LAG(revenue) OVER (ORDER BY month))
        / NULLIF(LAG(revenue) OVER (ORDER BY month), 0),
        2
    ) AS growth_pct
FROM monthly_revenue
ORDER BY month;

-- ------------------------------------------------------------------
-- Q2: What is the running cumulative revenue total by month?
--     Uses a window frame to compute running total.
-- ------------------------------------------------------------------
WITH monthly_revenue AS (
    SELECT
        DATE_TRUNC('month', o.order_purchase_timestamp)::DATE AS month,
        ROUND(SUM(oi.price)::NUMERIC, 2) AS revenue
    FROM olist_orders o
    JOIN olist_order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status NOT IN ('canceled', 'unavailable')
    GROUP BY month
)
SELECT
    month,
    revenue,
    ROUND(SUM(revenue) OVER (ORDER BY month ROWS UNBOUNDED PRECEDING), 2) AS cumulative_revenue
FROM monthly_revenue
ORDER BY month;

-- ------------------------------------------------------------------
-- Q3: Which payment methods generate the most revenue, and what is
--     their average installment count?
--     Demonstrates aggregation with multiple metrics per group.
-- ------------------------------------------------------------------
SELECT
    op.payment_type,
    COUNT(DISTINCT op.order_id) AS order_count,
    ROUND(SUM(op.payment_value)::NUMERIC, 2) AS total_revenue,
    ROUND(AVG(op.payment_installments)::NUMERIC, 2) AS avg_installments,
    ROUND(AVG(op.payment_value)::NUMERIC, 2) AS avg_order_value
FROM olist_order_payments op
GROUP BY op.payment_type
ORDER BY total_revenue DESC;

-- ------------------------------------------------------------------
-- Q4: Which months had the highest number of orders, and what was
--     the average order value?
--     Combines date truncation with aggregation.
-- ------------------------------------------------------------------
SELECT
    DATE_TRUNC('month', o.order_purchase_timestamp)::DATE AS month,
    COUNT(DISTINCT o.order_id) AS order_count,
    ROUND(AVG(oi.price)::NUMERIC, 2) AS avg_order_value,
    ROUND(SUM(oi.price)::NUMERIC, 2) AS total_revenue
FROM olist_orders o
JOIN olist_order_items oi ON o.order_id = oi.order_id
WHERE o.order_status NOT IN ('canceled', 'unavailable')
GROUP BY month
ORDER BY order_count DESC
LIMIT 12;
