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
- ![Monthly Gross Revenue](docs/monthly_revenue.png)
- ![Top 10 Categories by Item Revenue](docs/top_categories.png)
- ![Average Delivery Time by State](docs/delivery_sla_by_state.png)

## Data Notes
- Raw Olist CSVs and local DuckDB files (`olist_charts.duckdb`, `olist.duckdb`, `retail.duckdb`) are excluded from Git.
- Excluded `2018-09` and `2018-10` from the monthly revenue chart because they only had 1 and 4 orders (incomplete tail).
