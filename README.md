# Quick-Commerce Churn & Demand Analysis

Which customers are about to stop ordering, why do Indian quick-commerce users say they leave, and what should an app do about it?

I used 3.4 million Instacart orders (US, 2017) to find **who goes quiet and when**, built an early-warning model on each customer's first 3 orders, designed an A/B test for a fix, and tagged 59,677 one- and two-star Play Store reviews of Zepto, Blinkit and Instamart (India, 2026) to find **why users complain**.

## Key findings

- **People leave early and quietly.** 30.6% of customers went quiet for 30+ days. Customers with 10 or fewer orders are 50.7% of all customers but 71.2% of those who went quiet.
- **One long gap is the warning sign.** With no 30+ day gap in the first 3 orders, 23.5% go quiet; with one, 40.6%. A model using only the first 3 orders puts 49.6% of its riskiest 10% in the quiet group, against 12.5% of the safest 10% (4.0x).
- **The fix can be tested.** 58.1% of customers with no order by day 20 go quiet. A day-20 reminder test needs 9,615 customers per group to detect a 2-point drop (designed, not run).
- **In India, refunds and support come first.** Over the same 3 months (Sep-Nov 2026) they are 59.0% of Instamart, 46.5% of Zepto and 23.3% of Blinkit complaints. The keyword tagger was checked by hand on 200 reviews (precision 0.64).

The two data sources are different customers in different countries: the orders show the pattern, the reviews show the reasons.

## Dashboard

Power BI, 4 pages, one question each. [PDF](dashboard/quickcommerce_churn.pdf) · [how to open it and what each chart does](dashboard/README.md)

| | |
| --- | --- |
| ![Page 1: who is leaving?](dashboard/screenshots/page1.png) | ![Page 2: can we spot them early?](dashboard/screenshots/page2.png) |
| **1. Who is leaving?** New customers and people with long gaps | **2. Can we spot them early?** The first-3-orders model |
| ![Page 3: how do we test a fix?](dashboard/screenshots/page3.png) | ![Page 4: why do Indian users complain?](dashboard/screenshots/page4.png) |
| **3. How do we test a fix?** A/B test size, timing and what to offer | **4. Why do Indian users complain?** Review themes by app |

## Deliverables

- One-page memo: [docs/memo.md](docs/memo.md)
- Dashboard: [dashboard/quickcommerce_churn.pbip](dashboard/README.md) (open it, click Refresh, then Ctrl+S), [PDF](dashboard/quickcommerce_churn.pdf), [screenshots](dashboard/screenshots/)
- Demo video: [TBD]
- Full plan: [PRD.md](PRD.md) · AI work log: [docs/ai_work_log.md](docs/ai_work_log.md)

## Repo layout

```
scripts/     load the Instacart CSVs, collect the reviews, two hand-check tools for the review labels
dbt/         SQL models (staging -> marts) and 47 data tests, run on DuckDB
notebooks/   01-06, one per question; each writes its dashboard tables at the end
tests/       pytest checks (row counts, lapsed count, no review text published)
dashboard/   Power BI project, its CSVs (dashboard/data), screenshots and PDF
docs/        memo, charts, demo script, data collection notes, AI work log, LinkedIn post
data/        raw data and the DuckDB file (git-ignored, not published)
```

## Data

- Instacart Market Basket Analysis (Kaggle, public, anonymised): https://www.kaggle.com/datasets/psparks/instacart-market-basket-analysis
- Layer A: public Play Store reviews of Zepto, Blinkit and Swiggy Instamart (India)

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

**Lapse is a churn proxy, not churn.** These customers did order again, after a long gap. The data has no dates and no "last seen", so nobody can be shown to have left for good. Read "lapsed" as "went quiet for 30+ days".

### Limits

- No prices in Instacart, so impact is in orders and items, not money.
- No calendar dates; time is relative (order number, day of week, hour, days since prior order).
- `days_since_prior_order` is capped at 30 and is empty for each user's first order.
- `test` orders have no products and are left out of product analysis.
- US sample from 2017: findings are about behaviour patterns, not Indian market size.
- Reviews are not a random sample: unhappy users write more. Results show what complainers complain about.
- Reviews were collected with google-play-scraper. Google's terms discourage scraping, so this is a grey area. To keep it responsible: no reviewer names, hashed IDs, one collection run only, and no review text is published here, only counts, shares and paraphrased examples. Details in [docs/data_collection_notes.md](docs/data_collection_notes.md).
- No app prices. A price comparison across Blinkit, Zepto and Instamart was planned but dropped: all three apps' terms forbid collecting prices (details in [docs/data_collection_notes.md](docs/data_collection_notes.md)).

## How to run

Tested on Python 3.13 with the package versions pinned in `requirements.txt`. On 10 Dec 2026 these commands were run end to end in a fresh clone with a new environment: everything passed and the dashboard tables came out the same. Download the Kaggle zip and unzip the six CSVs into `data/raw/`.

```
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
python scripts/load_instacart.py
python scripts/collect_reviews.py
cd dbt
dbt build --profiles-dir .
cd ..
jupyter nbconvert --to notebook --execute --inplace notebooks/*.ipynb
pytest
```

- `collect_reviews.py` was run once, on 10 Dec 2026. Do not run it again unless you need a fresh copy of the reviews.
- Notebook 06's accuracy cells need the hand-label files in `data/raw/labels/`. They are not in the repo because they contain review text.
- Each notebook's last code cell writes the dashboard tables to `dashboard/data/`.
- `pytest` checks the row counts and the lapsed count, and that no review text appears in the notebooks or the dashboard data.

## Results

### Q1: Who is lapsing, and when? ([notebook](notebooks/01_retention_lapse.ipynb))

- About 23% of orders 2-4 come after a 30+ day gap, falling to 12.8% at order 10 and 4.9% at order 20 (11.5% across all repeat orders).
- 47.1% of customers with 4-5 orders are lapsed, against 2.4% of those with 41-100. Customers with 4-10 orders are 50.7% of all customers but 71.2% of lapsed customers.
- 53.7% of customers reach order 10, 26.2% reach order 20.
- Caution: part of the drop is selection. Customers who reach high order numbers were frequent buyers to begin with.

![Lapse rate by order number](docs/charts/01_lapse_rate_by_order.png)

![Share of customers still ordering](docs/charts/01_retention_curve.png)

### Q2: How do lapsing customers differ? ([notebook](notebooks/02_segments_rfm.ipynb))

- Timing is the clearest signal. 8.4% of customers who usually order within a week are lapsed, against 55.2% of those who usually wait 22-30 days.
- Lapsing repeats: 35.8% of lapsed customers' earlier orders already came after a 30+ day gap (loyal: 17.1%).
- Drift shows before the lapse: among customers with 11+ orders, lapsed customers' last 3 gaps were 2.0-3.8 days longer than their own average (loyal: 0.2-0.4).
- Basket size, department mix and reorder rate barely differ once order count is held equal.
- RFM segments: Loyal weekly 12.7%, Regular 30.3%, New & active 15.3%, Drifting 11.0%, Lapsed 30.6%. **Drifting** (latest gap 21-29 days) is the win-back target.

![Lapsed customers by usual gap](docs/charts/02_lapsed_by_usual_gap.png)

### Q3: Can we spot who will lapse from their first orders? ([notebook](notebooks/03_lapse_model.ipynb))

Features use **only each customer's first 3 orders** (`mart_early_features`). Every customer has at least 4 orders, so the order being predicted always comes later. 60/20/20 split by customer. Metrics are on the 41,242 held-out test customers.

| Model | ROC-AUC | PR-AUC | Precision, top 10% | Recall, top 10% |
| --- | --- | --- | --- | --- |
| Logistic regression (baseline) | 0.654 | 0.433 | 0.496 | 0.162 |
| LightGBM | 0.656 | 0.436 | 0.496 | 0.162 |

- 49.6% of the riskiest 10% lapsed, against 12.5% of the safest 10% and 30.6% on average.
- The signal is one simple thing, an early long gap. With no 30+ day gap in the first 3 orders, 23.5% of customers lapse; with one, 40.6%; with two, 50.0%. SHAP agrees: the top 3 drivers are the early gaps.
- LightGBM adds nothing over logistic regression, so the plain model is the one to use.
- Why not the whole history: an earlier version used all orders before the last one and scored AUC 0.765 (commit 8dd5521). But its top drivers were the most recent gaps, so it mostly learned "long gaps predict a long gap", close to the target itself. The first-3-orders model is weaker but answers the useful question, early enough to act. (First 5 orders would include the predicted order for the 21% of customers with only 4-5 orders.)

![Lapsed by risk decile](docs/charts/03_lapsed_by_risk_decile.png)

![SHAP: what the model relies on](docs/charts/03_shap_importance.png)

### Q4: What to stock, and when? ([notebook](notebooks/04_demand_heatmap.ipynb))

- 71.6% of orders arrive between 09:00 and 17:59. Days 0 and 1 carry about a third more orders than other days (17.5% and 17.2% vs 12.5-13.7%). Instacart does not say which weekday is day 0.
- All top 10 departments follow the same clock: peak hours 09:00-17:00, with 70.5-73.1% of their items in that window. Plan staff and restocking by total volume, not by department.
- This is US data from 2017. Use the method for an Indian dark store, not these hours.

![Orders by day and hour](docs/charts/04_orders_heatmap.png)

### Q5: What could win customers back? ([notebook](notebooks/05_bundles_ab_design.ipynb))

**Bundles:** pairs counted over all 3.2M prior orders in SQL. A pair must appear in 0.05% of orders and be bought by 0.5% of customers; same-aisle pairs (flavours of one product) are removed. The top pairs are recipe ingredients: 9 of the top 20 are salsa/taco ingredients (cilantro, jalapeño, limes, onions). Others: beans with corn or tomatoes, ginger with mint or coconut milk, hummus with pita chips. Bundle ideas: salsa kit, taco night, hummus + pita, curry base.

**A/B test, designed, not run:** a "your usual items" reminder at day 20 with no order. Baseline: 58.1% of customers who reach day 20 go on to lapse. Sample size per arm (alpha 0.05, power 0.8): 38,347 / 9,615 / 4,285 to detect a 1 / 2 / 3 point drop. Recommended: plan for 2 points, 19,230 customers in total.

### Q6: Why do Indian quick-commerce users say they leave? ([notebook](notebooks/06_review_themes.ipynb))

59,677 complaint reviews (1-2 stars) from Zepto, Blinkit and Instamart, tagged with 10 themes by keyword rules. These are shares *among complaints*, not how many users are unhappy.

- **Support and refunds lead everywhere.** Compared over the same 3 months (Sep-Nov 2026, because Blinkit's reviews only start on 18 Aug): 59.0% of Instamart, 46.5% of Zepto and 23.3% of Blinkit complaints. Instamart has only 334 complaints in those months, so its numbers are indicative.
- **Then it depends on the app** (Sep-Nov 2026):
  - Zepto: poor quality (22.5%), then app/payment problems (15.4%) and late delivery (14.3%).
  - Blinkit: prices and fees (17.9%), and 36.4% of complaints give no reason.
  - Instamart: high on every theme.
- **Zepto over 12 months:** late-delivery complaints fell from 23-24% (Mar-May 2026) to 14-15% from July, while price and fee complaints rose from about 9% to 15.5% by November.
- **Order cancelled** (10th theme, added after the labelled sample and NMF both found it): 6.6% of Zepto, 3.9% of Blinkit and 12.2% of Instamart complaints. The keyword "cancel" also catches users who could not cancel, so this is an upper bound.
- **Tagger accuracy:** all 200 labelled reviews checked by hand (I corrected 4 of the AI-drafted labels). Overall precision 0.64, recall 0.73. Best on refund and support (precision 0.75, recall 0.81), late delivery (0.69 / 0.77) and prices (0.69 / 0.78). It over-counts "no reason given" (27% tagged vs 12.5% labelled) and the delivery partner (15.5% vs 8.5%), and under-counts poor quality (15% vs 23%). So compare apps and months more than exact levels.
- **Instamart filter:** the Swiggy app mixes food delivery and Instamart, so Instamart reviews are picked by keyword ("instamart", "grocer"). 87 of 100 kept reviews checked by hand are really about Instamart; the rest are mainly Swiggy food delivery.

![Complaint themes by app](docs/charts/06_theme_share_by_app.png)

![Zepto complaint themes by month](docs/charts/06_theme_share_by_month.png)

## Next steps

- Ask Blinkit, Zepto and Swiggy for written permission to compare prices; their terms allow use with consent. Without it, no price data is collected.
- Run the day-20 reminder A/B test (designed in Q5) on a real app.
- Tag Hindi and Hinglish complaints, which the English keyword rules mostly miss.
- Join the two halves with real data. The order history (US 2017) and the reviews (India 2026) come from different customers, so they connect only through the story. At an app, link complaints to customer accounts and check: do customers who raised a refund or support complaint go quiet more often than those who did not?

## How I used AI

See [docs/ai_work_log.md](docs/ai_work_log.md).

**Summary:**
- **Who wrote the code:** Claude Code drafted all 28 code files (4 scripts, 11 dbt models, 6 dbt tests, 6 notebooks, 1 pytest file) and the Power BI project. I reviewed and directed every step.
- **Time:** actual time [TBD], against an estimate without AI of [TBD].
- **Mistakes caught:** 71 problems in AI-drafted work are logged with how each was caught. Most were caught by checks in the code: totals that must match, a hand-counted example, old vs new outputs compared. Others came from reading the charts and outputs, or from my own review (code too complex).
- **Mistakes that got published:** two reached GitHub before they were caught. An edit script emptied the README (restored in the next commit). And the docs said "49 data tests" when dbt's 49 passes included the models (there were 39 tests; now 47).
