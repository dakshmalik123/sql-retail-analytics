import os
import duckdb
import matplotlib.pyplot as plt

os.makedirs("docs", exist_ok=True)
con = duckdb.connect("olist_charts.duckdb")

# 1. Monthly Revenue Trend
df_rev = con.sql("""
    SELECT
        DATE_TRUNC('month', CAST(o.order_purchase_timestamp AS TIMESTAMP)) AS order_month,
        ROUND(SUM(oi.price + oi.freight_value), 2) AS gross_revenue
    FROM olist_orders o
    JOIN olist_order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status NOT IN ('canceled', 'unavailable')
    AND CAST(o.order_purchase_timestamp AS TIMESTAMP) < TIMESTAMP '2018-09-01'
    GROUP BY 1
    ORDER BY 1
""").df()

plt.figure(figsize=(10, 4.5))
plt.plot(df_rev["order_month"], df_rev["gross_revenue"], marker="o", linewidth=2)
plt.title("Monthly Gross Revenue (Olist)")
plt.ylabel("Gross Revenue (BRL)")
plt.xlabel("Order Month")
plt.xticks(rotation=45)
plt.grid(axis="y", linestyle="--", alpha=0.5)
plt.tight_layout()
plt.savefig("docs/monthly_revenue.png", dpi=150)
plt.close()

# 2. Top 10 Categories by Item Revenue
df_cat = con.sql("""
    SELECT
        COALESCE(t.product_category_name_english, p.product_category_name, 'unknown') AS category,
        ROUND(SUM(oi.price), 2) AS item_revenue
    FROM olist_order_items oi
    JOIN olist_orders o ON oi.order_id = o.order_id
    JOIN olist_products p ON oi.product_id = p.product_id
    LEFT JOIN product_category_name_translation t
        ON p.product_category_name = t.product_category_name
    WHERE o.order_status NOT IN ('canceled', 'unavailable')
    GROUP BY 1
    ORDER BY 2 DESC
    LIMIT 10
""").df().iloc[::-1]

plt.figure(figsize=(9, 5))
plt.barh(df_cat["category"], df_cat["item_revenue"])
plt.title("Top 10 Product Categories by Item Revenue")
plt.xlabel("Item Revenue (BRL)")
plt.ylabel("Product Category")
plt.tight_layout()
plt.savefig("docs/top_categories.png", dpi=150)
plt.close()

# 3. Delivery SLA by Top 10 States (Volume)
df_sla = con.sql("""
    SELECT
        c.customer_state AS state,
        COUNT(*) AS delivered_orders,
        ROUND(AVG(DATE_DIFF('day', CAST(o.order_purchase_timestamp AS DATE), CAST(o.order_delivered_customer_date AS DATE))), 1) AS avg_delivery_days,
        ROUND(100.0 * AVG(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END), 2) AS late_delivery_pct
    FROM olist_orders o
    JOIN olist_customers c ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
      AND o.order_delivered_customer_date IS NOT NULL
    GROUP BY 1
    ORDER BY delivered_orders DESC
    LIMIT 10
""").df().sort_values("avg_delivery_days", ascending=True)

plt.figure(figsize=(9, 5))
plt.barh(df_sla["state"], df_sla["avg_delivery_days"])
plt.title("Avg Delivery Time (Days) — Top 10 States by Order Volume")
plt.xlabel("Average Delivery Days")
plt.ylabel("Customer State")
plt.tight_layout()
plt.savefig("docs/delivery_sla_by_state.png", dpi=150)
plt.close()

print("Done! Saved 3 charts to docs/") 