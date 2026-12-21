-- 1. Monthly revenue & order trend with MoM growth
WITH monthly_orders AS (
    SELECT
        DATE_TRUNC('month', CAST(o.order_purchase_timestamp AS TIMESTAMP)) AS order_month,
        COUNT(DISTINCT o.order_id) AS orders_count,
        SUM(oi.price + oi.freight_value) AS gross_revenue
    FROM olist_orders o
    JOIN olist_order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status NOT IN ('canceled', 'unavailable')
    GROUP BY 1
)
SELECT
    order_month,
    orders_count,
    ROUND(gross_revenue, 2) AS gross_revenue,
    ROUND(
        100.0 * (gross_revenue - LAG(gross_revenue) OVER (ORDER BY order_month))
        / NULLIF(LAG(gross_revenue) OVER (ORDER BY order_month), 0),
        2
    ) AS mom_growth_pct
FROM monthly_orders
ORDER BY order_month;

-- 2. Top 10 product categories by revenue (translated)
SELECT
    COALESCE(t.product_category_name_english, p.product_category_name, 'unknown') AS category,
    COUNT(DISTINCT oi.order_id) AS orders_count,
    COUNT(*) AS items_sold,
    ROUND(SUM(oi.price), 2) AS item_revenue
FROM olist_order_items oi
JOIN olist_products p ON oi.product_id = p.product_id
LEFT JOIN product_category_name_translation t
    ON p.product_category_name = t.product_category_name
GROUP BY 1
ORDER BY item_revenue DESC
LIMIT 10;

-- 3. Payment method mix & average installments
SELECT
    payment_type,
    COUNT(*) AS payment_rows,
    ROUND(AVG(payment_installments), 2) AS avg_installments,
    ROUND(SUM(payment_value), 2) AS total_payment_value
FROM olist_order_payments
GROUP BY 1
ORDER BY total_payment_value DESC;

-- 4. Delivery performance: avg delivery days & late-delivery rate by state
SELECT
    c.customer_state,
    COUNT(*) AS delivered_orders,
    ROUND(AVG(DATE_DIFF('day', CAST(o.order_purchase_timestamp AS TIMESTAMP), CAST(o.order_delivered_customer_date AS TIMESTAMP))), 1) AS avg_delivery_days,
    ROUND(100.0 * SUM(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END) / COUNT(*), 2) AS late_delivery_pct
FROM olist_orders o
JOIN olist_customers c ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY 1
ORDER BY delivered_orders DESC
LIMIT 10;

-- 5. Customer repeat-purchase rate (using customer_unique_id)
WITH customer_orders AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders
    FROM olist_orders o
    JOIN olist_customers c ON o.customer_id = c.customer_id
    WHERE o.order_status NOT IN ('canceled', 'unavailable')
    GROUP BY 1
)
SELECT
    COUNT(*) AS total_unique_customers,
    SUM(CASE WHEN total_orders > 1 THEN 1 ELSE 0 END) AS repeat_customers,
    ROUND(100.0 * SUM(CASE WHEN total_orders > 1 THEN 1 ELSE 0 END) / COUNT(*), 2) AS repeat_rate_pct
FROM customer_orders;