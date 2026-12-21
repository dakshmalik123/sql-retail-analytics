-- 1. Seller performance tiering (NTILE + PERCENT_RANK)
WITH seller_stats AS (
    SELECT
        oi.seller_id,
        COUNT(DISTINCT oi.order_id) AS total_orders,
        ROUND(SUM(oi.price), 2) AS total_revenue,
        ROUND(AVG(oi.price), 2) AS avg_item_price
    FROM olist_order_items oi
    JOIN olist_orders o
        ON oi.order_id = o.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY 1
    HAVING COUNT(DISTINCT oi.order_id) >= 10
)
SELECT
    seller_id,
    total_orders,
    total_revenue,
    avg_item_price,
    ROUND(PERCENT_RANK() OVER (ORDER BY total_revenue), 3) AS revenue_pct_rank,
    NTILE(4) OVER (ORDER BY total_revenue DESC) AS revenue_quartile
FROM seller_stats
ORDER BY total_revenue DESC
LIMIT 15;

-- 2. RFM-style customer segmentation (Recency, Frequency, Monetary)
WITH max_date AS (
    SELECT MAX(CAST(order_purchase_timestamp AS DATE)) AS ref_date
    FROM olist_orders
    WHERE order_status NOT IN ('canceled', 'unavailable')
),
customer_rfm AS (
    SELECT
        c.customer_unique_id,
        DATE_DIFF('day', MAX(CAST(o.order_purchase_timestamp AS DATE)), (SELECT ref_date FROM max_date)) AS recency_days,
        COUNT(DISTINCT o.order_id) AS frequency,
        ROUND(SUM(oi.price), 2) AS monetary
    FROM olist_orders o
    JOIN olist_customers c
        ON o.customer_id = c.customer_id
    JOIN olist_order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status NOT IN ('canceled', 'unavailable')
    GROUP BY 1
),
rfm_scores AS (
    SELECT
        *,
        NTILE(4) OVER (ORDER BY recency_days ASC) AS r_score,
        CASE WHEN frequency > 1 THEN 4 ELSE 1 END AS f_score,
        NTILE(4) OVER (ORDER BY monetary DESC) AS m_score
    FROM customer_rfm
)
SELECT
    CASE
        WHEN frequency > 1 AND r_score <= 2 THEN 'Repeat - Recent'
        WHEN frequency > 1 THEN 'Repeat - Older'
        WHEN r_score = 1 AND m_score = 1 THEN 'One-Time High Value (Recent)'
        WHEN m_score = 1 THEN 'One-Time High Value (Older)'
        ELSE 'Standard One-Time Buyer'
    END AS segment,
    COUNT(*) AS customers,
    ROUND(AVG(recency_days), 1) AS avg_recency_days,
    ROUND(AVG(monetary), 2) AS avg_monetary
FROM rfm_scores
GROUP BY 1
ORDER BY customers DESC;

-- 3. Monthly customer acquisition & repeat cohort summary
WITH first_order AS (
    SELECT
        c.customer_unique_id,
        DATE_TRUNC('month', MIN(CAST(o.order_purchase_timestamp AS TIMESTAMP))) AS cohort_month,
        COUNT(DISTINCT o.order_id) AS lifetime_orders
    FROM olist_orders o
    JOIN olist_customers c
        ON o.customer_id = c.customer_id
    WHERE o.order_status NOT IN ('canceled', 'unavailable')
    GROUP BY 1
)
SELECT
    cohort_month,
    COUNT(*) AS new_customers,
    CAST(SUM(CASE WHEN lifetime_orders > 1 THEN 1 ELSE 0 END) AS INTEGER) AS eventually_repeated,
    ROUND(100.0 * SUM(CASE WHEN lifetime_orders > 1 THEN 1 ELSE 0 END) / COUNT(*), 2) AS repeat_rate_pct
FROM first_order
GROUP BY 1
ORDER BY 1;