-- ============================================================
-- 03_product_and_category.sql
-- Business questions about product performance and categories
-- Techniques: window functions (RANK), joins, subqueries, CTEs
-- ============================================================

-- ------------------------------------------------------------------
-- Q8: What are the top 3 products per category by total revenue?
--     Uses RANK() partitioned by category to find the best performers.
-- ------------------------------------------------------------------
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
SELECT
    product_category_name,
    product_id,
    revenue,
    rank_in_category
FROM ranked
WHERE rank_in_category <= 3
ORDER BY product_category_name, rank_in_category;

-- ------------------------------------------------------------------
-- Q9: Which product categories have above-average revenue per order
--     but below-average review scores?
--     Demonstrates CTE chaining and joining aggregated metrics.
-- ------------------------------------------------------------------
WITH category_metrics AS (
    SELECT
        p.product_category_name,
        ROUND(AVG(oi.price)::NUMERIC, 2) AS avg_revenue_per_order,
        ROUND(AVG(r.review_score)::NUMERIC, 2) AS avg_review_score,
        COUNT(DISTINCT oi.order_id) AS order_count
    FROM olist_products p
    JOIN olist_order_items oi ON p.product_id = oi.product_id
    JOIN olist_orders o ON oi.order_id = o.order_id
    LEFT JOIN olist_order_reviews r ON o.order_id = r.order_id
    WHERE o.order_status = 'delivered'
      AND p.product_category_name IS NOT NULL
    GROUP BY p.product_category_name
),
overall_avg AS (
    SELECT
        AVG(oi.price) AS overall_avg_revenue,
        AVG(r.review_score) AS overall_avg_score
    FROM olist_order_items oi
    JOIN olist_orders o ON oi.order_id = o.order_id
    LEFT JOIN olist_order_reviews r ON o.order_id = r.order_id
    WHERE o.order_status = 'delivered'
)
SELECT
    cm.product_category_name,
    cm.avg_revenue_per_order,
    cm.avg_review_score,
    cm.order_count
FROM category_metrics cm, overall_avg oa
WHERE cm.avg_revenue_per_order > oa.overall_avg_revenue
  AND cm.avg_review_score < oa.overall_avg_score
  AND cm.order_count >= 10
ORDER BY cm.avg_revenue_per_order DESC;

-- ------------------------------------------------------------------
-- Q10: Which product categories have the highest return/cancellation rate?
--      Demonstrates FILTER inside COUNT with ratio calculation.
-- ------------------------------------------------------------------
SELECT
    p.product_category_name,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT o.order_id) FILTER (
        WHERE o.order_status IN ('canceled', 'unavailable')
    ) AS canceled_or_unavailable,
    ROUND(
        100.0 * COUNT(DISTINCT o.order_id) FILTER (
            WHERE o.order_status IN ('canceled', 'unavailable')
        ) / NULLIF(COUNT(DISTINCT o.order_id), 0),
        2
    ) AS cancellation_rate_pct
FROM olist_products p
JOIN olist_order_items oi ON p.product_id = oi.product_id
JOIN olist_orders o ON oi.order_id = o.order_id
WHERE p.product_category_name IS NOT NULL
GROUP BY p.product_category_name
HAVING COUNT(DISTINCT o.order_id) >= 20
ORDER BY cancellation_rate_pct DESC
LIMIT 15;

-- ------------------------------------------------------------------
-- Q11: What are the physical characteristics of top-selling products?
--      Demonstrates statistical aggregation on numeric columns.
-- ------------------------------------------------------------------
SELECT
    p.product_category_name,
    COUNT(*) AS product_count,
    ROUND(AVG(p.product_weight_g)::NUMERIC, 2) AS avg_weight_g,
    ROUND(AVG(p.product_length_cm)::NUMERIC, 2) AS avg_length_cm,
    ROUND(AVG(p.product_height_cm)::NUMERIC, 2) AS avg_height_cm,
    ROUND(AVG(p.product_width_cm)::NUMERIC, 2) AS avg_width_cm,
    ROUND(AVG(p.product_photos_qty)::NUMERIC, 2) AS avg_photos
FROM olist_products p
WHERE p.product_category_name IS NOT NULL
GROUP BY p.product_category_name
ORDER BY product_count DESC
LIMIT 15;
