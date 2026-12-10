# PRD: Quick-Commerce Churn & Demand Analysis (AI-first)

**Owner:** Pragatheesh Senthil · **Created:** 10 Dec 2026 · **Updated:** 10 Dec 2026 (v1.2) · **Status:** In progress (v1.2)
**Time budget:** 10–12 hours/week · **Target finish:** ~6 weeks (mid-January 2027)

**Change log**
- v1.1 (10 Dec 2026): Added two India data layers: (A) public Play Store reviews of Zepto, Blinkit and Swiggy Instamart, and (B) a one-time price and availability snapshot from the same three apps. Added Q6–Q7, FR10–FR11, new definitions (marked *proposed*), and two extra weeks.
- v1.2 (10 Dec 2026): **Dropped Layer B (price snapshot).** All three apps' terms forbid collecting prices, by bots or by hand (see `docs/data_collection_notes.md`). Under section 14's rule (drop an app whose terms forbid collection, never work around it), the whole layer goes: G10, Q7, FR11 and the price definitions are removed, the dashboard's 4th page becomes "India: reviews", and the plan is one week shorter.

---

## 0. How to use this document (read first, AI assistants included)

This PRD is the single source of truth for the project. Paste it at the start of any new chat (Claude, VS Code Claude) and keep it in the repo root as `PRD.md`.

**Rules for any AI assistant working on this project**

1. **Never invent numbers.** Every number in the README, memo, dashboard or resume must come from code that was actually run on the data. If a result is not computed yet, leave `[TBD]`.
2. **AI drafts, Pragatheesh verifies.** Write code that is easy to check. After each analysis step, suggest at least one check (row counts, totals that must match, a hand-checked example).
3. **Log AI work.** After each session, add a row to `docs/ai_work_log.md` (template in section 12): what AI drafted, time taken, what was wrong, how it was caught.
4. **Ask before changing a definition** in section 5 (churn, lapse, cohorts, metrics). Definitions are fixed once agreed.
5. **Analytics project only.** No claims about Instacart's real business results; this is a public, anonymised sample.
6. **Explain code in plain English** when asked, so every line can be defended in an interview.
7. **Keep it simple.** Prefer DuckDB SQL + pandas over heavy infrastructure.

---

## 1. Summary

An end-to-end analysis of ~3 million real grocery orders, built the way a quick-commerce analytics team (Zepto, Blinkit, Instamart) would work: find which customers are about to stop ordering, why, who is at risk now, what to stock and when, and what could win customers back. Done AI-first, with every AI-assisted step verified and logged.

The Instacart orders give the **behaviour** (who drifts away and when). Two India layers add what Instacart cannot:
- **Layer A: public app reviews** of Zepto, Blinkit and Instamart give the **customer's own reasons** for leaving, in the Indian market, with real dates.
- ~~Layer B: a one-time price and availability snapshot~~ **Dropped in v1.2**: the apps' terms forbid collecting prices.

**One-line pitch:** *"Which customers are about to stop ordering, why do Indian quick-commerce users say they leave, and what should an app stock and push to keep them?"*

## 2. Problem statement

Quick-commerce apps lose money in two ways:
- **Customers drift away** after a few orders, and acquiring a new customer costs far more than keeping one.
- **Dark stores mis-stock**: too little of what is demanded at a given hour, too much of what is not.

Teams need to know who is drifting, why, and which actions (reminders, bundles, stocking) are worth testing.

## 3. Goals and non-goals

**Goals**
- G1. Define churn (lapse) clearly and measure retention by cohort.
- G2. Explain how lapsing customers differ from loyal ones.
- G3. Score every active customer for lapse risk, with reasons (explainable model).
- G4. Map demand by hour × day × department for stocking and staffing.
- G5. Find product pairs bought together, for bundles.
- G6. Design (not run) an A/B test for a win-back reminder, with sample size.
- G7. Deliver a one-page recommendation memo and a dashboard a manager understands in 10 seconds.
- G8. Show an AI-first workflow: time saved and AI errors caught, documented.
- G9. Find the main complaint themes in Indian quick-commerce app reviews, and how they change month by month and between apps (Layer A).
- ~~G10. Compare prices across apps and pincodes (Layer B).~~ Dropped in v1.2.

**Non-goals**
- No revenue or rupee impact from the Instacart data (it has no prices). No rupee figures anywhere.
- No linking of Instacart customers to Indian reviews: they are separate sources answering separate questions.
- No collecting personal data: no reviewer names or IDs stored, nothing behind a login, no account creation.
- No ongoing or repeated scraping; reviews were collected once.
- No app price collection of any kind (the apps' terms forbid it).
- No real-time system, no app, no chatbot.
- No claims that the A/B test was run.
- No deep-learning models; explainable models only.

## 4. Data

**Source:** Instacart Market Basket Analysis (public, anonymised), Kaggle: https://www.kaggle.com/datasets/psparks/instacart-market-basket-analysis

**Tables** (verify row counts on load and record them in the README):

| Table | Key columns | Approx. size |
| --- | --- | --- |
| `orders` | order_id, user_id, eval_set (prior/train/test), order_number, order_dow, order_hour_of_day, days_since_prior_order | ~3.4M orders, ~206k users |
| `order_products__prior` | order_id, product_id, add_to_cart_order, reordered | ~32M rows |
| `order_products__train` | same as prior | ~1.4M rows |
| `products` | product_id, product_name, aisle_id, department_id | ~50k |
| `aisles` | aisle_id, aisle | 134 |
| `departments` | department_id, department | 21 |

**Known limits (state these in the README)**
- No prices → impact in orders/items, not money.
- No calendar dates → time is relative (order number, day of week, hour, days since prior order).
- `days_since_prior_order` is **capped at 30** and is NULL for each user's first order.
- `test` orders have no products → exclude from product-level analysis.
- Data is a US sample from 2017; findings are about behaviour patterns, not Indian market sizes.

### 4.2 Layer A: Play Store reviews (India)

| Item | Plan |
| --- | --- |
| Apps | Zepto, Blinkit, Swiggy (Instamart reviews sit inside the Swiggy app; filter by keywords such as "instamart", "grocery", "dark store") |
| Source | Public Google Play reviews, country = India, language = English (Hindi/Hinglish kept in a separate column, not analysed in v1) |
| Tool | `google-play-scraper` (Python), sorted by newest, paged until the cut-off date |
| Window | Last 12 months (Dec 2025 – Dec 2026) |
| Target volume | ~20k reviews per app, ~60k total (record actual counts in the README) |
| Fields kept | review_id (hashed), app, rating (1–5), text, date, app_version, thumbs_up_count |
| Fields dropped at collection | reviewer name, profile image, any reply metadata that names a person |
| Storage | `data/raw/reviews/` (git-ignored). Only aggregates and short paraphrased examples go in the README, memo or dashboard |

**Known limits (state in the README)**
- Reviewers are not a random sample: unhappy users write more reviews. Results show **what complainers complain about**, not how many users are unhappy.
- The Swiggy app mixes food delivery and Instamart; keyword filtering will miss or misfile some reviews. Report the filter's precision from a hand-checked sample.
- Play Store may not return the full history; record the earliest date actually collected per app.

### 4.3 Layer B: price and availability snapshot (India) — DROPPED in v1.2

*Kept for the record. The plan below was not carried out because all three apps' terms forbid collecting prices.*

| Item | Plan |
| --- | --- |
| Apps | Blinkit, Zepto, Swiggy Instamart |
| Basket | ~100 everyday items, same brand and pack size on every app (e.g. Amul Taaza 500 ml, Britannia bread 400 g, eggs 6-pack). List fixed in `data/reference/basket.csv` before collection |
| Locations | 8 pincodes in one city (e.g. Chennai or Bengaluru), chosen to mix central and outer areas |
| Size | 100 items × 3 apps × 8 pincodes ≈ 2,400 rows |
| Fields | app, pincode, item_key, product_name, pack_size, mrp, selling_price, discount_pct, in_stock, delivery_eta_min, delivery_fee, collected_at |
| Method | **Option 1 (default):** ready-made Apify actors for each app, ~$5–15 total. **Option 2:** own Playwright script (more learning, much more time, breaks often) |
| Timing | One run on a single weekday, 11:00–13:00, to keep time-of-day effects out |
| Rules | Check each app's Terms of Use first and record the decision in `docs/data_collection_notes.md`. Public pages only, no login, slow request rate, one run only |

**Known limits (state in the README)**
- One day, one city: a snapshot, not a trend. Prices and stock change hourly.
- Item matching across apps is manual and may be imperfect; report how many of the 100 items matched on all three apps.
- If one app cannot be collected (blocked, or its terms forbid it), drop it and say so. Do not fill gaps by estimation.

## 5. Definitions (fixed once agreed)

| Term | Definition |
| --- | --- |
| **Lapse (churn proxy)** | An order whose `days_since_prior_order` = 30 (the cap), i.e. the customer went 30+ days without ordering. |
| **Lapsed customer** | A customer whose **latest** order (highest order_number, including train/test orders) came after a 30+ day gap. *Chosen 10 Dec 2026 (Week 1); matches the model target. Flags 63,186 of 206,209 customers (30.6%). Rejected: "2+ lapses in history", 52.2%.* |
| **Lapse-risk label (for the model)** | For each customer, using **only the first 3 orders** as features: target = 1 if the last order's gap is 30+ days, else 0. *Changed 10 Dec 2026, approved by Pragatheesh: the all-orders version mostly learned recent gaps, close to the target. 3 orders, not 5, because 21% of customers have only 4-5 orders.* |
| **Cohort** | Customers grouped by total orders reached (order-number cohorts), since calendar dates are not available. |
| **Retention curve** | Share of customers who reach order N, for N = 1…100. |
| **Reorder rate** | Share of items in an order that the customer bought before (`reordered` = 1). |
| **Basket size** | Number of products in an order. |
| **Order gap** | `days_since_prior_order` (capped at 30). |
| **Demand index** | Orders (or items) in a department for an hour × day cell, divided by the department's average cell. |
| **RFM** | Recency = gap before latest order; Frequency = total orders; Monetary proxy = average basket size (no prices). |
| **Complaint review** | A review with rating 1 or 2. *Confirmed 10 Dec 2026.* |
| **Review theme** | One of 10, set 10 Dec 2026 from a read of 200 complaint reviews: late delivery; missing or wrong item; poor quality, expired or damaged; refund and customer support; prices, fees and offers; app, payment or address problems; rude delivery partner; out of stock or area not served; order cancelled; no reason given (none of the others). A review can carry more than one theme. *Confirmed 10 Dec 2026; "order cancelled" added the same day after the labelled sample and NMF both showed it.* |
| **Theme share** | Complaint reviews tagged with a theme ÷ all complaint reviews, per app per month. *Confirmed 10 Dec 2026.* |
| **Instamart review** | A Swiggy review whose text mentions "instamart" or "grocer". *Confirmed 10 Dec 2026.* Other Swiggy reviews (food delivery) are left out. |
| ~~Basket price~~ *(dropped v1.2)* | Sum of selling prices for items available on all three apps at a pincode. |
| ~~Price index~~ *(dropped v1.2)* | An app's basket price ÷ the cheapest app's basket price at the same pincode (1.00 = cheapest). |
| ~~Out-of-stock rate~~ *(dropped v1.2)* | Basket items listed but shown unavailable ÷ basket items listed, per app per pincode. |

*Definitions marked "proposed" must be confirmed by Pragatheesh before use (rule 4).*

## 6. Research questions and outputs

| # | Question | Method | Output |
| --- | --- | --- | --- |
| Q1 | Who is lapsing, and when? | SQL: lapse rate by order number; retention curve; median gap by cohort | Retention chart + lapse-rate table |
| Q2 | Why do lapsing customers differ? | Compare lapsed vs loyal: basket size, reorder rate, gap trend, department mix; RFM segments | Comparison table + segment chart |
| Q3 | Who is at risk now? | Logistic regression baseline → LightGBM; SHAP for reasons | Model scores, metrics, top reasons |
| Q4 | What to stock, when? | SQL demand heatmap by hour × day × department | Heatmap + peak-hour table |
| Q5 | What could win them back? | Association rules (support, confidence, lift); A/B test design with power analysis | Bundle list + test plan with sample size |
| Q6 | Why do Indian quick-commerce users say they leave? (Layer A) | Rule-based theme tagging, checked against a 200-review hand-labelled sample; theme share by app and month; TF-IDF + NMF topics as a cross-check | Theme-share chart by app + monthly trend + tagging accuracy |
| ~~Q7~~ | *Dropped in v1.2 (apps' terms forbid price collection).* ~~How do price and stock-outs differ by app and area?~~ | SQL on the snapshot: price index, discount, out-of-stock rate, delivery fee and ETA by app × pincode | Comparison table + pincode map or bar chart |

## 7. Functional requirements

**FR1. Data load & modelling**
- Load raw CSVs into DuckDB.
- dbt-duckdb models: `stg_*` (staging, one per table), `int_user_orders`, `int_order_items`, `mart_user_features`, `mart_demand_heatmap`, `mart_retention`.
- dbt tests: unique/not-null keys; `order_dow` in 0–6; `order_hour_of_day` in 0–23; `days_since_prior_order` in 0–30 or NULL only for order_number = 1; every order_products row joins to an order and a product.

**FR2. Retention & lapse analysis (Q1, Q2)**
- Retention curve, lapse rate by order number, median gap by cohort.
- Lapsed vs loyal comparison on at least 5 features.
- RFM segments (4–6 segments with business names, e.g. "Loyal weekly", "Drifting").

**FR3. Lapse-risk model (Q3)**
- Features built only from each customer's first 3 orders (every customer has 4+, so no leakage).
- Group split by `user_id` (train/validation/test).
- Baseline: logistic regression. Main: LightGBM.
- Report ROC-AUC, PR-AUC, precision and recall in the top 10% riskiest customers.
- SHAP: global feature importance + 3 example customer explanations in plain English.

**FR4. Demand heatmap (Q4)**
- Orders and items by hour × day, overall and for top 10 departments.
- Identify peak windows per department.

**FR5. Bundles (Q5a)**
- Association rules on prior orders (sample if needed for memory), filter obvious pairs, keep top 20 by lift with minimum support.

**FR6. A/B test design (Q5b)**
- Hypothesis: a "your usual items" reminder sent at day 20 of no order reduces lapse.
- Primary metric: lapse rate; guardrail: unsubscribe/complaint rate (stated, not measured).
- Use baseline lapse rate from the data; compute sample size per arm for minimum detectable effects of 1, 2 and 3 percentage points at alpha = 0.05, power = 0.8.
- Clearly labelled **"designed, not run"**.

**FR7. Dashboard**
- Power BI, 4 pages: Retention & lapse, At-risk customers & reasons, How to test a fix (A/B design), India: reviews. *Changed 10 Dec 2026, approved by Pragatheesh: the demand page used US 2017 hours and bundles that do not carry over to India; the heatmap and bundles stay in notebook 04-05 and the README. Later the same day the hours chart and top 5 bundles came back on page 3 as support for the test (when to send, what to offer), labelled US 2017 data, after the user asked for more charts.*
- Export as PDF + screenshots in the README (and a public link if published).

**FR8. Memo & README**
- One-page memo: 3 findings, 3 actions, what to test next.
- README: question, data + limits, method, results, how to run, "How I used AI" section, link to memo, dashboard and demo video.

**FR9. AI work log**
- `docs/ai_work_log.md` updated every session (section 12).

**FR10. Reviews layer (Q6)**
- `scripts/collect_reviews.py`: collects reviews for the three apps, drops personal fields, hashes review IDs, saves one Parquet file per app with a collection timestamp.
- dbt: `stg_reviews`, `mart_review_themes`. Tests: review_id unique, rating in 1–5, date within the collection window, no name column present.
- Hand-label 200 reviews (stratified by app and rating); report precision and recall of the theme tagger on them. If AI helps label, log it and hand-check at least 100.
- Notebook `06_review_themes.ipynb`: theme share by app, by month; top themes among 1–2 star reviews; how themes map to Instacart lapse drivers from Q2 (discussion only, no data join).

**FR11. Price snapshot layer (Q7) — DROPPED in v1.2** (not built; kept for the record)
- `data/reference/basket.csv`: the fixed 100-item list, written before collection.
- `scripts/collect_prices.py` (or an Apify run config saved in `scripts/apify/`): one run, all apps × pincodes.
- dbt: `stg_prices`, `mart_price_comparison`. Tests: price > 0, selling_price ≤ mrp, in_stock is boolean, one row per app × pincode × item_key.
- Notebook `07_price_availability.ipynb`: price index, discount and out-of-stock rate by app × pincode; items most often out of stock.
- `docs/data_collection_notes.md`: terms of use checked, date, settings, row counts, anything that failed.

## 8. Tech stack

| Purpose | Tool |
| --- | --- |
| Language | Python 3.11 |
| SQL engine | DuckDB |
| Transformations + tests | dbt-core + dbt-duckdb |
| Analysis | pandas (or Polars), SQL |
| Modelling | scikit-learn, LightGBM |
| Explainability | SHAP |
| Bundles | mlxtend (apriori / association rules) |
| A/B design | statsmodels (power analysis) |
| Charts | matplotlib / plotly |
| Dashboard | Power BI |
| Code quality | Git, GitHub, pytest |
| Optional | BigQuery sandbox (run marts in the cloud), GitHub Actions (run dbt tests on push) |
| AI assistants | Claude (chat + VS Code), others as needed, all logged |
| Review collection | google-play-scraper (Python) |
| Text analysis | scikit-learn (TF-IDF, NMF), regex/keyword rules |

## 9. Repository structure

```
quickcommerce-churn/
├── PRD.md
├── README.md
├── data/
│   ├── raw/              # Kaggle CSVs (git-ignored)
│   │   ├── reviews/      # Play Store reviews, Parquet (git-ignored)
│   └── qc.duckdb         # git-ignored
├── scripts/
│   ├── load_instacart.py
│   ├── collect_reviews.py
├── dbt/
│   ├── models/staging/
│   ├── models/intermediate/
│   ├── models/marts/
│   └── tests/
├── notebooks/
│   ├── 01_retention_lapse.ipynb
│   ├── 02_segments_rfm.ipynb
│   ├── 03_lapse_model.ipynb
│   ├── 04_demand_heatmap.ipynb
│   ├── 05_bundles_ab_design.ipynb
│   ├── 06_review_themes.ipynb
├── src/                  # reusable feature and metric code
├── tests/                # pytest checks on features and metrics
├── dashboard/            # .pbix, PDF export, screenshots
├── docs/
│   ├── memo.md
│   ├── ai_work_log.md
│   ├── data_collection_notes.md
│   └── data_quality_report.md
└── requirements.txt
```

## 10. Milestones (10–12 hours/week)

| Week | Work | Done when |
| --- | --- | --- |
| 1 | Repo setup, data load into DuckDB, dbt staging + tests, row counts recorded, final lapse definition chosen. **Also:** run `collect_reviews.py` once (it runs in the background) | `dbt build` passes; counts in README; raw reviews saved |
| 2 | Q1 + Q2: retention, lapse rates, lapsed vs loyal, RFM segments. **Also:** check terms of use *(done: terms forbid price collection, Layer B dropped)* | Notebooks 01–02 run end to end; charts saved |
| 3 | Q3: features, baseline + LightGBM, SHAP. ~~Also: run the one-time price snapshot~~ *(dropped)* | Metrics table + 3 explained customers |
| 4 | Q4 + Q5: heatmap, bundles, A/B sample size | Notebooks 04–05 done |
| 5 | Q6: theme list, hand-label 200 reviews, tagger, theme shares; dbt `stg_reviews` + `mart_review_themes` + tests | Notebook 06 done; tagger accuracy reported; `dbt build` passes |
| 6 | Power BI dashboard (4 pages, 4th is "India: reviews"), memo, README, AI work log tidy-up, 3-minute demo video, LinkedIn post | Definition of done (section 11) met |

**Data collection time estimate (hands-on hours, not waiting time)**

| Task | Estimate | Notes |
| --- | --- | --- |
| Reviews: write + test script | 2–3 h | Library does the heavy lifting |
| Reviews: run for 3 apps (~60k) | 1–2 h of run time, unattended | Paged requests with pauses; can run while working on Week 1 |
| Reviews: clean, dedupe, filter Instamart from Swiggy | 2–3 h | |
| **Layer A total** | **~5–8 h** | |
| Prices: check terms, pick pincodes, build 100-item basket | 3–4 h | Basket must be same brand + pack size across apps |
| Prices: run Apify actors (Option 1) | 2–3 h incl. setup | ~$5–15 of Apify credit |
| Prices: own Playwright scraper (Option 2, instead) | 15–25 h | Location pop-ups, changing page structure, blocking |
| Prices: match items across apps, clean | 3–4 h | Manual matching is the slow part |
| **Layer B total** | **Dropped in v1.2: 0 h** | |

## 11. Definition of done (acceptance criteria)

- [ ] Repo runs from scratch with documented commands (`pip install -r requirements.txt`, load script, `dbt build`, notebooks).
- [ ] All dbt tests and pytest checks pass.
- [ ] Every number in README, memo and dashboard traces to a notebook cell or SQL model.
- [ ] Data limits (section 4) stated in the README.
- [ ] Model metrics reported on a held-out test set, with a logistic baseline for comparison.
- [ ] A/B test labelled "designed, not run".
- [ ] Dashboard: 4 pages, readable in 10 seconds per page.
- [ ] Review data holds no personal fields; collection notes record terms checked, dates, settings and row counts.
- [x] Review theme tagger accuracy reported on the hand-labelled sample (all 200 checked by hand, 10 Dec 2026).
- [ ] Review bias and one-day snapshot limits stated in the README.
- [ ] Memo fits one page.
- [ ] AI work log has an entry for every session, including at least the AI errors caught.
- [ ] Demo video (≤3 minutes) linked.

## 12. AI work log template (`docs/ai_work_log.md`)

| Date | Step | AI tool | What AI drafted | Time (actual) | Time estimate without AI | What AI got wrong | How I caught it |
| --- | --- | --- | --- | --- | --- | --- | --- |
| | | | | | | | |

**Summary line for the README (fill at the end):** "AI drafted [X] of [Y] code files; the project took [N] days vs an estimated [M] without AI; my checks caught [Z] AI errors before publishing."

## 13. Resume and LinkedIn templates (fill only with real results)

- Analysed 3M+ quick-commerce grocery orders with SQL (DuckDB, dbt) and Python; found [finding on when customers lapse].
- Built a lapse-risk model (LightGBM, ROC-AUC [score]) with SHAP explanations, flagging [X]% of customers as at risk with [precision] precision in the top decile.
- Mapped demand by hour, day and department and identified [N] bundle opportunities; designed an A/B test needing [N] users per arm to detect a [X]-point drop in lapse rate.
- Collected and analysed [N] Play Store reviews of Zepto, Blinkit and Instamart; found [theme] was the top complaint ([X]% of 1–2 star reviews), with a tagger checked at [precision] precision on a hand-labelled sample.
- Delivered the analysis AI-first in [N] days; my verification checks caught [Z] AI errors before publishing.

## 14. Risks and mitigations

| Risk | Mitigation |
| --- | --- |
| 32M-row table too heavy for laptop memory | Use DuckDB SQL for aggregation; sample users for association rules |
| Data leakage in the model | Build features only from orders before the last one; split by user |
| Churn proxy questioned in interviews | State the cap-at-30 limit and why the proxy is reasonable |
| AI-generated code with silent errors | Checks after every step; log every caught error |
| Scope creep | Stick to Q1–Q6; anything new goes to a "Next steps" list in the README |
| An app's terms forbid automated collection, or it blocks requests | Check terms in Week 2; drop that app and say so; never work around blocks. *Happened: all three apps forbid it, Layer B dropped in v1.2* |
| Review bias (complainers over-represented) | Report theme *shares among complaints*, not "% of users unhappy" |
| Instamart reviews mixed into Swiggy app | Keyword filter + hand-check 100 filtered reviews; report precision |
| Extra weeks push the finish date | Layer B was cut (v1.2); Layer A stays |

## 15. Interview talking points (prepare after building)

- Why lapse is defined as a 30+ day gap, and its limits.
- How leakage was avoided in the model.
- One SHAP explanation for a real customer, in plain words.
- How the A/B sample size was calculated, and why it was not run.
- One AI error caught and how.
- Why reviews show complaint themes but not how many users are unhappy.
- Why the price snapshot was dropped: all three apps' terms forbid collecting prices, so it was cut rather than worked around.
