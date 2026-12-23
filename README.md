# SQL Retail Analytics (Olist)

End-to-end SQL analytics project using **DuckDB** on the Olist e-commerce dataset, structured around data quality auditing before business reporting.

## Repository Structure
- `schema/create_tables.sql` — Table definitions and data load setup
- `queries/data_audit.sql` — Grain/uniqueness checks, null timestamp counts, order status breakdown, and price/freight anomaly checks
- `queries/business_insights.sql` — Monthly revenue & MoM growth, top 10 categories, payment mix, delivery SLA by state, and repeat purchase rate

## Data Quality & Modeling Notes
- **Grain & keys:** Verified row counts vs. distinct primary keys across orders, customers, products, and sellers before joining.
- **Revenue definitions:** Excluded `canceled` and `unavailable` orders for trend analysis; separated item revenue (`price`) from gross line-item value (`price + freight_value`).
- **Customer identity:** Computed repeat rate using `customer_unique_id` rather than order-scoped `customer_id`.

## Key Findings

### 1. Monthly Revenue & Order Trend
- **Peak month:** **November 2017** with **7,421 orders** and **1,172,191.68** gross revenue (**+53.28%** MoM).
- **Strongest steady months (2018):** March 2018 (**7,168 orders**, **1,152,656.99**), April 2018 (**6,919 orders**, **1,156,248.89**), and May 2018 (**6,833 orders**, **1,145,686.46**).
- **Partial edge months:** September 2016 (2 orders), December 2016 (1 order), and September 2018 (1 order) show sharp MoM swings due to incomplete month coverage.

### 2. Top 10 Product Categories (by Item Revenue)
1. **health_beauty** — 8,836 orders | 9,670 items | **1,258,681.34**
2. **watches_gifts** — 5,624 orders | 5,991 items | **1,205,005.68**
3. **bed_bath_table** — 9,417 orders | 11,115 items | **1,036,988.68**
4. **sports_leisure** — 7,720 orders | 8,641 items | **988,048.97**
5. **computers_accessories** — 6,689 orders | 7,827 items | **911,954.32**
6. **furniture_decor** — 6,449 orders | 8,334 items | **729,762.49**
7. **cool_stuff** — 3,632 orders | 3,796 items | **635,290.85**
8. **housewares** — 5,884 orders | 6,964 items | **632,248.66**
9. **auto** — 3,897 orders | 4,235 items | **592,720.11**
10. **garden_tools** — 3,518 orders | 4,347 items | **485,256.46**

### 3. Payment Method Mix
- **credit_card:** 76,795 rows | avg **3.51** installments | **12,542,084.19** total value
- **boleto:** 19,784 rows | avg **1.00** installment | **2,869,361.27** total value
- **voucher:** 5,775 rows | avg **1.00** installment | **379,436.87** total value
- **debit_card:** 1,529 rows | avg **1.00** installment | **217,989.79** total value
- **not_defined:** 3 rows | avg **1.00** installment | **0.00** total value

### 4. Delivery Performance (Top 10 States by Volume)
| State | Delivered Orders | Avg Delivery (Days) | Late Delivery % |
| :--- | :---: | :---: | :---: |
| SP | 40,494 | 8.7 | 5.89% |
| RJ | 12,350 | 15.2 | 13.47% |
| MG | 11,354 | 11.9 | 5.61% |
| RS | 5,344 | 15.2 | 7.15% |
| PR | 4,923 | 11.9 | 5.00% |
| SC | 3,546 | 14.9 | 9.76% |
| BA | 3,256 | 19.3 | 14.84% |
| DF | 2,080 | 12.9 | 7.07% |
| ES | 1,995 | 15.7 | 12.23% |
| GO | 1,957 | 15.5 | 8.18% |

### 5. Customer Repeat Rate
- **Total unique customers:** `94,990`
- **Repeat customers:** `2,888`
- **Repeat purchase rate:** **`3.04%`**

## How to Run
```bash
python3 -c "import duckdb; con = duckdb.connect('olist.duckdb'); [print(con.sql(q).df(), '\n') for q in open('queries/business_insights.sql').read().split(';') if q.strip()]"
```

## Charts
![Monthly Gross Revenue](docs/monthly_revenue.png)
![Top 10 Categories by Item Revenue](docs/top_categories.png)
![Average Delivery Time by State](docs/delivery_sla_by_state.png)

## Data Notes
- Raw Olist CSVs and local DuckDB files (`olist_charts.duckdb`, `olist.duckdb`, `retail.duckdb`) are excluded from Git.
- Excluded `2018-09` and `2018-10` from the monthly revenue chart because they only had 1 and 4 orders (incomplete tail).

## Advanced SQL Analytics (`queries/advanced_analytics.sql`)

### 1. Seller Performance Tiering (`NTILE` & `PERCENT_RANK`)
- **Top seller (`4869f7a5dfa277a7dca6462dcf3b52b2`)** generated **226,987.93** in revenue across **1,124** delivered orders (`avg_item_price`: 197.72, `revenue_pct_rank`: `1.000`).
- Top 15 sellers by revenue all sit in **`revenue_quartile = 1`**, with revenues ranging from **111,126.73** to **226,987.93**.

### 2. Customer RFM Segmentation
| Segment | Customers | Avg Recency (Days) | Avg Monetary |
|---|---:|---:|---:|
| Standard One-Time Buyer | 70,068 | 243.3 | 78.46 |
| One-Time High Value (Older) | 16,590 | 305.6 | 351.65 |
| One-Time High Value (Recent) | 5,438 | 63.4 | 362.87 |
| Repeat - Recent | 1,500 | 117.1 | 263.48 |
| Repeat - Older | 1,307 | 358.6 | 255.77 |

*Key insight:* Most customers are one-time buyers; high-value recent one-timers (`5,438` customers, avg spend `362.87`) are the best retention opportunity.

![RFM Segments](assets/rfm_segments.png)
*Customer counts by RFM segment; recent high-value one-time buyers are the clearest retention target.*

### 3. Monthly Repeat Cohorts
- Early 2017 cohorts had the highest repeat rates (peaking at **7.31%** in Jan 2017 and **5.38%** in Jun 2017).
- Repeat rates taper down in later 2018 cohorts (e.g., **0.56%** in Aug 2018) because newer customers have had less time to place a second order.

![Monthly Repeat Rate](assets/cohort_repeat_rate.png)
*Repeat purchase rate by acquisition cohort (excluding months with fewer than 50 new customers).*

## How to Run

```bash
pip install -r requirements.txt
python advancedsqlcharts.py
```

## Key Recommendations

- **Target recent high-value one-timers:** Run post-purchase and second-order incentives on `One-Time High Value (Recent)` buyers first, since they already spend heavily and are still fresh.
- **Protect top-tier seller capacity:** Audit stockouts, fulfillment SLAs, and commission terms for top-quartile sellers driving the bulk of revenue.
- **Separate cohort maturity from churn:** Before treating later 2018 cohort drops as product decay, normalize repeat rates by observation window so newer cohorts are not judged unfairly against older ones.
- **Keep audit gates in reporting:** Retain the `>= 50` new-customer cohort filter and incomplete-tail exclusions in dashboard views so small-sample spikes do not skew decisions.

## 📊 Power BI Dashboard

An interactive 2-page Power BI dashboard built on the cleaned Olist dataset to explore sales trends, payment methods, product categories, and delivery status.

### 1. Sales Overview
Includes KPIs for **Total Revenue (13.59M)** and **Total Orders (99.441K)**, revenue trend by year, payment value by payment type, and a `customer_state` slicer.

![Sales Overview](https://raw.githubusercontent.com/dakshmalik123/sql-retail-analytics/main/Sales%20overview.png)

### 2. Products & Delivery
Displays the **Top 10 Product Categories by Revenue**, order status breakdown (Count Distinct of `order_id`), **Total Freight Cost (2.25M)**, and an interactive `order_status` slicer.

![Products & Delivery](https://raw.githubusercontent.com/dakshmalik123/sql-retail-analytics/main/Products%20%26%20Delivery.png)

### Downloads
* [Download Interactive Dashboard (`olist_dashboard.pbix`)](olist_dashboard.pbix) — *Open in Power BI Desktop for live slicers and cross-filtering*
* [View Static Report (`olist_dashboard.pdf`)](olist_dashboard.pdf)

## Excel Analytics Workbook
- **File:** `olist_excel_analytics.xlsx` (multi-sheet workbook covering `Orders`, `Payments`, `Summary`, and `Sheet6`).
- **Data Cleaning & Lookups:** Formatted `Orders` as an Excel Table (`Cmd + T`), cleaned `order_status` using `TRIM()`, standardized purchase dates (`short_date_order_purchase`), and mapped `payment_value` and payment types using `XLOOKUP` and `INDEX`/`MATCH`.
- **Summary & Aggregations:** - Built conditional summaries using `SUMIFS` and `COUNTIFS` to reconcile delivered order revenue (`96,478` delivered orders; `8,328,503.62` for 2018+ delivered orders, `15,169,012.43` total delivered, and `15,744,810.66` grand total).
- **Dashboard (`Sheet6`):** PivotTable anchored at `A1` in Tabular Form (`order_status` and `Years` vs. `Sum of payment_value`), paired with an interactive `order_status` Slicer and PivotChart.

![Excel Dashboard Preview](excel_dashboard.png)
