-- ============================================================
-- 04_delivery_and_operations.sql
-- Business questions about logistics, delivery performance, and
-- seller operations
-- Techniques: date arithmetic, conditional aggregation, CTEs,
--   multiple join types
-- ============================================================

-- ------------------------------------------------------------------
-- Q12: What is the average delivery delay (actual vs. estimated) per
--      state, and how does it correlate with review scores?
--      Uses date arithmetic (EXTRACT(EPOCH ...) / 86400 for days).
-- ------------------------------------------------------------------
SELECT
    c.customer_state,
    COUNT(*) AS deliveries,
    ROUND(
        AVG(EXTRACT(EPOCH FROM (
            o.order_delivered_customer_date - o.order_estimated_delivery_date
        )) / 86400)::NUMERIC,
        2
    ) AS avg_delay_days,
    ROUND(AVG(r.review_score)::NUMERIC, 2) AS avg_review_score,
    ROUND(
        CORR(
            EXTRACT(EPOCH FROM (
                o.order_delivered_customer_date - o.order_estimated_delivery_date
            )) / 86400,
            r.review_score
        )::NUMERIC,
        3
    ) AS delay_score_corr
FROM olist_orders o
JOIN olist_customers c ON o.customer_id = c.customer_id
LEFT JOIN olist_order_reviews r ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_estimated_delivery_date IS NOT NULL
GROUP BY c.customer_state
HAVING COUNT(*) >= 50
ORDER BY avg_delay_days DESC;

-- ------------------------------------------------------------------
-- Q13: Which sellers consistently ship before the shipping limit date,
--      and how does that affect their review scores?
--      Demonstrates a subquery to flag on-time shippers.
-- ------------------------------------------------------------------
WITH seller_shipping AS (
    SELECT
        s.seller_id,
        s.seller_state,
        COUNT(*) AS total_shipments,
        COUNT(*) FILTER (
            WHERE oi.shipping_limit_date >= o.order_delivered_carrier_date
        ) AS on_time_shipments,
        ROUND(AVG(r.review_score)::NUMERIC, 2) AS avg_score
    FROM olist_sellers s
    JOIN olist_order_items oi ON s.seller_id = oi.seller_id
    JOIN olist_orders o ON oi.order_id = o.order_id
    LEFT JOIN olist_order_reviews r ON o.order_id = r.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY s.seller_id, s.seller_state
)
SELECT
    seller_state,
    COUNT(*) AS seller_count,
    ROUND(AVG(100.0 * on_time_shipments / NULLIF(total_shipments, 0)), 2) AS avg_on_time_pct,
    ROUND(AVG(avg_score), 2) AS avg_score,
    ROUND(CORR(
        100.0 * on_time_shipments / NULLIF(total_shipments, 0),
        avg_score
    )::NUMERIC, 3) AS ontime_score_corr
FROM seller_shipping
WHERE total_shipments >= 10
GROUP BY seller_state
ORDER BY avg_on_time_pct DESC;

-- ------------------------------------------------------------------
-- Q14: What is the distribution of freight costs relative to product
--      prices — are there categories where freight dominates?
--      Demonstrates ratio calculation in aggregation.
-- ------------------------------------------------------------------
SELECT
    p.product_category_name,
    COUNT(*) AS orders,
    ROUND(AVG(oi.price)::NUMERIC, 2) AS avg_product_price,
    ROUND(AVG(oi.freight_value)::NUMERIC, 2) AS avg_freight,
    ROUND(
        AVG(100.0 * oi.freight_value / NULLIF(oi.price, 0))::NUMERIC,
        2
    ) AS avg_freight_pct_of_price,
    ROUND(SUM(oi.freight_value)::NUMERIC, 2) AS total_freight
FROM olist_order_items oi
JOIN olist_products p ON oi.product_id = p.product_id
JOIN olist_orders o ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered'
  AND p.product_category_name IS NOT NULL
  AND oi.price > 0
GROUP BY p.product_category_name
HAVING COUNT(*) >= 20
ORDER BY avg_freight_pct_of_price DESC
LIMIT 15;

-- ------------------------------------------------------------------
-- Q15: What is the weekly order volume trend — are there seasonal
--      patterns?
--      Uses date truncation to week-level aggregation.
-- ------------------------------------------------------------------
SELECT
    DATE_TRUNC('week', o.order_purchase_timestamp)::DATE AS week_start,
    COUNT(DISTINCT o.order_id) AS orders,
    ROUND(SUM(oi.price)::NUMERIC, 2) AS revenue,
    COUNT(DISTINCT o.customer_id) AS unique_customers
FROM olist_orders o
JOIN olist_order_items oi ON o.order_id = oi.order_id
WHERE o.order_status NOT IN ('canceled', 'unavailable')
GROUP BY week_start
ORDER BY week_start;
