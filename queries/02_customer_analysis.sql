-- ============================================================
-- 02_customer_analysis.sql
-- Business questions about customer behaviour and segmentation
-- Techniques: CTEs, date functions, self-joins, window functions
-- ============================================================

-- ------------------------------------------------------------------
-- Q5: Which customer cohorts (by first purchase month) have the
--     best 90-day retention rate?
--     A cohort is defined by the month of a customer's first order.
--     Retention = % of cohort customers who placed another order
--     within 90 days of their first.
-- ------------------------------------------------------------------
WITH first_purchase AS (
    SELECT
        c.customer_unique_id,
        MIN(o.order_purchase_timestamp) AS first_order_date,
        DATE_TRUNC('month', MIN(o.order_purchase_timestamp))::DATE AS cohort_month
    FROM olist_customers c
    JOIN olist_orders o ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),
subsequent_orders AS (
    SELECT DISTINCT
        c.customer_unique_id,
        o.order_purchase_timestamp
    FROM olist_customers c
    JOIN olist_orders o ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
)
SELECT
    fp.cohort_month,
    COUNT(DISTINCT fp.customer_unique_id) AS cohort_size,
    COUNT(DISTINCT so.customer_unique_id) AS retained_90d,
    ROUND(
        100.0 * COUNT(DISTINCT so.customer_unique_id)
        / NULLIF(COUNT(DISTINCT fp.customer_unique_id), 0),
        2
    ) AS retention_pct
FROM first_purchase fp
LEFT JOIN subsequent_orders so
    ON fp.customer_unique_id = so.customer_unique_id
    AND so.order_purchase_timestamp > fp.first_order_date
    AND so.order_purchase_timestamp <= fp.first_order_date + INTERVAL '90 days'
GROUP BY fp.cohort_month
HAVING COUNT(DISTINCT fp.customer_unique_id) >= 30
ORDER BY fp.cohort_month;

-- ------------------------------------------------------------------
-- Q6: What is the repeat purchase rate — what percentage of customers
--     have placed more than one order?
--     Demonstrates subquery with HAVING and ratio calculation.
-- ------------------------------------------------------------------
WITH customer_order_counts AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS order_count
    FROM olist_customers c
    JOIN olist_orders o ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT
    COUNT(*) AS total_customers,
    COUNT(*) FILTER (WHERE order_count > 1) AS repeat_customers,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE order_count > 1) / COUNT(*),
        2
    ) AS repeat_purchase_pct,
    ROUND(AVG(order_count), 2) AS avg_orders_per_customer
FROM customer_order_counts;

-- ------------------------------------------------------------------
-- Q7: Which states have the highest concentration of customers, and
--     what is their average order value?
--     Joins customers → orders → items with geographic aggregation.
-- ------------------------------------------------------------------
SELECT
    c.customer_state,
    COUNT(DISTINCT c.customer_unique_id) AS unique_customers,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(AVG(oi.price)::NUMERIC, 2) AS avg_order_value,
    ROUND(
        COUNT(DISTINCT o.order_id)::NUMERIC
        / NULLIF(COUNT(DISTINCT c.customer_unique_id), 0),
        2
    ) AS orders_per_customer
FROM olist_customers c
JOIN olist_orders o ON c.customer_id = o.customer_id
JOIN olist_order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY unique_customers DESC;
