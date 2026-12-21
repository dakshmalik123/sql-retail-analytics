-- 1. Grain audit
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT order_id) AS distinct_orders
FROM orders;

-- 2. Missing foreign keys
SELECT
    COUNT(*) FILTER (WHERE c.customer_id IS NULL) AS missing_customers,
    COUNT(*) FILTER (WHERE p.product_id IS NULL)  AS missing_products,
    COUNT(*) FILTER (WHERE s.store_id IS NULL)    AS missing_stores
FROM orders o
LEFT JOIN customers c ON o.customer_id = c.customer_id
LEFT JOIN products  p ON o.product_id  = p.product_id
LEFT JOIN stores    s ON o.store_id    = s.store_id;

-- 3. Enriched revenue by city, mall, and category
WITH enriched AS (
    SELECT
        o.order_id,
        o.order_date,
        o.quantity,
        o.payment_method,
        c.customer_id,
        c.segment,
        s.store_id,
        s.shopping_mall,
        s.city,
        p.product_id,
        p.category,
        p.unit_price,
        o.quantity * p.unit_price AS gross_revenue
    FROM orders o
    LEFT JOIN customers c ON o.customer_id = c.customer_id
    LEFT JOIN products  p ON o.product_id  = p.product_id
    LEFT JOIN stores    s ON o.store_id    = s.store_id
)
SELECT
    city,
    shopping_mall,
    category,
    COUNT(DISTINCT order_id) AS orders_count,
    SUM(quantity) AS total_units,
    SUM(gross_revenue) AS revenue
FROM enriched
GROUP BY 1, 2, 3
ORDER BY revenue DESC NULLS LAST;