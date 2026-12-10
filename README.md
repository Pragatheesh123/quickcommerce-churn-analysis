# Quick-Commerce Churn & Demand Analysis

Which customers are about to stop ordering, why do Indian quick-commerce users say they leave, and what should an app stock and push to keep them?

Full plan: [PRD.md](PRD.md)

## Data

- Instacart Market Basket Analysis (Kaggle, public, anonymised): https://www.kaggle.com/datasets/psparks/instacart-market-basket-analysis
- Layer A: public Play Store reviews of Zepto, Blinkit and Swiggy Instamart (India)
- Layer B: one-time price and availability snapshot from the same three apps

Row counts after load (from `scripts/load_instacart.py`, 10 Dec 2026):

| Table | Rows |
| --- | --- |
| orders | 3,421,083 |
| order_products__prior | 32,434,489 |
| order_products__train | 1,384,617 |
| products | 49,688 |
| aisles | 134 |
| departments | 21 |

Users: 206,209. Orders by set: prior 3,214,874 · train 131,209 · test 75,000. Every user has between 4 and 100 orders (median 10).

Play Store reviews (from `scripts/collect_reviews.py`, 10 Dec 2026):

| App | Reviews | Earliest | Latest |
| --- | --- | --- | --- |
| Zepto | 81,683 | 2025-12-01 | 2026-12-09 |
| Blinkit | 150,000 (cap reached) | 2026-08-18 | 2026-12-09 |
| Swiggy (food + Instamart, not filtered yet) | 150,000 (cap reached) | 2025-12-28 | 2026-12-09 |
| **Total** | **381,683** | | |

Zepto covers the full 12 months. Swiggy misses most of December 2025. Blinkit gets about 40,000 reviews a month, so the 150,000 cap only reaches back to mid-August 2026.

### Lapse definition

A customer is **lapsed** if their latest order came after a gap of 30+ days (the data's cap). This flags 63,186 of 206,209 customers (30.6%).

### Limits

- No prices in Instacart, so impact is in orders and items, not money.
- No calendar dates; time is relative (order number, day of week, hour, days since prior order).
- `days_since_prior_order` is capped at 30 and is empty for each user's first order.
- `test` orders have no products and are left out of product analysis.
- US sample from 2017: findings are about behaviour patterns, not Indian market size.
- Reviews are not a random sample: unhappy users write more. Results show what complainers complain about.
- The price data is one day in one city, not a trend.

## How to run

Tested on Python 3.13. Download the Kaggle zip and unzip the six CSVs into `data/raw/`.

```
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
python scripts/load_instacart.py
python scripts/collect_reviews.py
cd dbt
dbt build --profiles-dir .
```

## Results

[TBD]

## How I used AI

See [docs/ai_work_log.md](docs/ai_work_log.md). Summary: [TBD]
