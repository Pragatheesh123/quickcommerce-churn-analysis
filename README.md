# Quick-Commerce Churn & Demand Analysis

Which customers are about to stop ordering, why do Indian quick-commerce users say they leave, and what should an app stock and push to keep them?

Full plan: [PRD.md](PRD.md)

## Data

- Instacart Market Basket Analysis (Kaggle, public, anonymised): https://www.kaggle.com/datasets/psparks/instacart-market-basket-analysis
- Layer A: public Play Store reviews of Zepto, Blinkit and Swiggy Instamart (India)
- Layer B: one-time price and availability snapshot from the same three apps

Row counts after load:

| Table | Rows |
| --- | --- |
| orders | [TBD] |
| order_products__prior | [TBD] |
| order_products__train | [TBD] |
| products | [TBD] |
| aisles | [TBD] |
| departments | [TBD] |

### Limits

- No prices in Instacart, so impact is in orders and items, not money.
- No calendar dates; time is relative (order number, day of week, hour, days since prior order).
- `days_since_prior_order` is capped at 30 and is empty for each user's first order.
- `test` orders have no products and are left out of product analysis.
- US sample from 2017: findings are about behaviour patterns, not Indian market size.
- Reviews are not a random sample: unhappy users write more. Results show what complainers complain about.
- The price data is one day in one city, not a trend.

## How to run

```
pip install -r requirements.txt
python scripts/load_instacart.py
cd dbt
dbt build --profiles-dir .
```

## Results

[TBD]

## How I used AI

See [docs/ai_work_log.md](docs/ai_work_log.md). Summary: [TBD]
