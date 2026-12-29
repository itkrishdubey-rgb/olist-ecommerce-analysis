# Olist E-commerce: Business Health Check (SQL)

![SQL](https://img.shields.io/badge/SQL-MySQL%208-4479A1) ![Workbench](https://img.shields.io/badge/Tool-MySQL%20Workbench-00758F)

**Tool:** MySQL 8 (Workbench) · **Dataset:** Olist Brazilian E-commerce (~100k orders, 2016–2018)

## The story in one line
Olist grew fast, but it runs on one-time buyers, and late deliveries are quietly destroying customer satisfaction.

## Business problem
Olist is a Brazilian marketplace that connects small sellers to customers. As an analyst, I was asked a simple question by management:
**"How healthy is the business, and where should we focus next?"**

I answered it with 8 SQL questions covering size, growth, products, regions, delivery, customer satisfaction, payments and retention.

## Dataset
8 tables loaded into MySQL: `orders`, `customers`, `order_items`, `payments`, `reviews`, `products`, `sellers`, `category_translation`.

Important detail: `customer_id` is created **per order**, while `customer_unique_id` is the **real person**. All customer counts use `customer_unique_id`.

## Key numbers (delivered orders, values in BRL R$)

| Metric | Value |
|---|---|
| Delivered orders | 96,477 |
| Unique customers | 93,357 |
| Revenue (payments) | R$ 15.42M |
| Average order value | R$ 159.86 |
| Average delivery time | 12.5 days |
| Late deliveries | 8.11% |
| Repeat customers | 3.00% |

## What I found

![Monthly revenue](images/01_monthly_revenue.png)

**1. Fast growth, then a plateau (Q2)**
Revenue for Jan–Aug 2018 was R$ 8.45M vs R$ 3.47M for Jan–Aug 2017 (**+143%**). November 2017 (Black Friday) was the biggest month: 7,289 orders, +63% vs October. In 2018, orders levelled off at about 6,000–7,000 per month.

**2. Top categories (Q3)**
`health_beauty` earns the most (R$ 1.23M), followed by `watches_gifts` (R$ 1.17M). `bed_bath_table` has the most orders (9,272) but lower prices.

![Revenue by state](images/03_revenue_by_state.png)

**3. Three states make most of the money (Q4)**
São Paulo (37.4%), Rio de Janeiro (13.3%) and Minas Gerais (11.8%) together bring **62.5% of revenue**.

![Late vs on-time reviews](images/02_late_vs_reviews.png)

**4. Late deliveries destroy reviews (Q5 + Q6)**
8.11% of orders arrive after the promised date. Those orders average **2.57 stars vs 4.29** for on-time orders, and **54% of them get a 1–2 star review vs 9.2%** for on-time orders (about 6x more).

**5. Customers pay with credit cards in instalments (Q7)**
Credit cards are 73.9% of payments, with an average of 3.5 instalments. Boleto (bank slip) is second at 19%.

**6. Almost nobody comes back (Q8)**
**97% of customers ordered only once.** Just 2,801 customers (3%) made a repeat purchase.

## Insights → So what → Action

| Insight | So what | Action |
|---|---|---|
| Late orders get 54% bad reviews vs 9.2% on time | Delivery is the biggest controllable driver of satisfaction, and bad reviews hurt sellers and future sales | Fix the slowest routes/sellers first, set more realistic delivery estimates, and send proactive delay messages |
| 97% of customers buy only once | Growth depends almost fully on new customers, which is expensive | Start post-purchase emails and a first-repeat voucher, starting with high-volume categories like bed_bath_table and health_beauty |
| SP + RJ + MG = 62.5% of revenue | High dependence on 3 states; any service problem there hits the whole business | Protect delivery quality in SP first, and test growth campaigns in the South (RS, PR, SC ≈ 14.5% today) |

## Data notes and assumptions
- Only `delivered` orders are used for revenue, growth, states, delivery and retention (cancelled orders are not real sales). Q7 (payments) uses all payment records.
- Q1/Q2/Q4 revenue = `payment_value` (includes shipping). Q3 revenue = item `price` only, so the totals don't match on purpose.
- The dataset starts in late 2016 and ends in Aug 2018, so 2016 months are tiny and are not a real trend.
- 8 delivered orders have no delivery date and are excluded from Q5/Q6.

## Repository structure
```
olist-ecommerce-analysis/
├── sql/
│   ├── 01_create_tables.sql
│   ├── 02_load_data.sql
│   ├── 03_row_counts.sql
│   └── 04_business_health_check.sql   <- the 8 analysis queries
├── scripts/clean_reviews.py           <- makes reviews_clean.tsv for MySQL
├── results/                           <- CSV output of each query
├── images/                            <- charts used in this README
└── README.md
```

## How to run
1. Download the [Olist dataset from Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) and run `01_create_tables.sql`.
2. Review comments contain line breaks that break `LOAD DATA`, so first run `python scripts/clean_reviews.py olist_order_reviews_dataset.csv reviews_clean.tsv`.
3. Copy the CSVs and `reviews_clean.tsv` to MySQL's `Uploads` folder and run `02_load_data.sql`.
4. Check the load with `03_row_counts.sql`.
5. Run `04_business_health_check.sql` query by query and compare with the files in `results/`.

## SQL skills used
JOINs (inner and left) · GROUP BY · aggregate functions · CASE WHEN · DATE_FORMAT / DATEDIFF · COALESCE · CTEs (`WITH`) · window functions (`SUM() OVER ()`)

---
**Krish Pravin Dubey** · B.Sc. IT (2027) · Data Analytics Portfolio
[Portfolio](https://working-thorn-e3a.notion.site/Krish-Dubey-Data-Analytics-Portfolio-41096e3daed5812092cbe73fb5ba5fa4) · [LinkedIn](https://www.linkedin.com/in/krishpravindubey) · [GitHub](https://github.com/itkrishdubey-rgb)
