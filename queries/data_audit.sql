-- ==========================================
-- OLIST DATA QUALITY AUDIT
-- ==========================================

-- 1. Grain Check: Total rows vs. Unique primary keys
SELECT 'olist_orders' AS table_name, COUNT(*) AS total_rows, COUNT(DISTINCT order_id) AS unique_keys FROM olist_orders
UNION ALL
SELECT 'olist_customers', COUNT(*), COUNT(DISTINCT customer_id) FROM olist_customers
UNION ALL
SELECT 'olist_products', COUNT(*), COUNT(DISTINCT product_id) FROM olist_products
UNION ALL
SELECT 'olist_sellers', COUNT(*), COUNT(DISTINCT seller_id) FROM olist_sellers;

-- 2. Check NULLs in olist_orders
SELECT
    COUNT(*) AS total_orders,
    COUNT(*) - COUNT(order_status) AS null_status,
    COUNT(*) - COUNT(order_approved_at) AS null_approved_at,
    COUNT(*) - COUNT(order_delivered_carrier_date) AS null_shipped_date,
    COUNT(*) - COUNT(order_delivered_customer_date) AS null_delivered_date
FROM olist_orders;

-- 3. Check order status breakdown
SELECT
    order_status,
    COUNT(*) AS order_count 
FROM olist_orders
GROUP BY order_status
ORDER BY order_count DESC;

-- 4. Check for negative or zero prices / freight in order items
SELECT 
    COUNT(*) AS total_items,
    SUM(CASE WHEN price <= 0 THEN 1 ELSE 0 END) AS bad_price_rows,
    SUM(CASE WHEN freight_value < 0 THEN 1 ELSE 0 END) AS negative_freight_rows
FROM olist_order_items; 