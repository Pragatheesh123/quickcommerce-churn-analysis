# Power BI dashboard

`quickcommerce_churn.pbip` is a **Power BI Project**: a normal Power BI report saved as text files instead of a single `.pbix`, so every change shows up in git.

## Open it

1. Double-click `quickcommerce_churn.pbip`. It was tested with Power BI Desktop 2.160 (Microsoft Store version).
2. Click **Home → Refresh**, then **Ctrl+S**. The project is stored in git without data (the saved copy in `.pbi/cache.abf` is not committed), so the first open is empty. The refresh loads the CSVs from `dashboard/data/`; saving keeps the data for the next open.
3. If the repo is not at `D:\projects\churn analysis`, refresh will fail. Fix it with **Transform data → Edit parameters → DataFolder** and point it at your `dashboard\data\` folder, ending with `\`.

## What is inside

The dashboard tells one story in 4 steps, one per page. Every page has the same layout:

- **Header bar (navy):** the step ("Step 1 of 4 · Who is leaving?") and the answer in one line.
- **4 big numbers:** the proof behind the headline.
- **3 charts:** the bars the story is about are navy, the rest light grey, so the eye goes to the point.
- **"What to do" strip:** the action in one line, and the limits in small print.
- **Slicers:** page 3 has a Day picker (the hours chart and the 09:00-18:00 card follow it). Page 4 has an App picker and a Zepto theme picker. On page 4, clicking an app in one chart also filters the other app chart. Hovering any bar or point shows its exact value.

| Page | Headline | Big numbers | Charts |
| --- | --- | --- | --- |
| 1. Who is leaving? | Most customers who go quiet had 10 or fewer orders | 206,209 customers; 30.6% went quiet; 51% have 10 or fewer orders; 71% of those who went quiet do | Went quiet by orders placed; by usual days between orders; share still ordering by order number |
| 2. Can we spot them early? | One long gap in the first 3 orders is the warning sign | 4.0x (riskiest 10% vs safest 10%); 49.6% riskiest 10%; 12.5% safest 10%; AUC 0.656 | Went quiet by risk group; by 30+ day gaps in the first 3 orders; top 5 SHAP risk signals |
| 3. How do we test a fix? | Test a day-20 reminder before rolling it out | 58% lapse after day 20 with no order; 9,615 per group; 19,230 in total; 72% of orders 09:00-18:00 | Customers needed per group for a 1, 2 or 3 point drop; share of orders by hour (when to send); top 5 bundle pairs (what to offer). Hours and bundles are US 2017 data |
| 4. Why do Indian users complain? | Refunds and support are the top complaint on every app | Refund and support share, Sep-Nov 2026: Zepto 47%, Blinkit 23%, Instamart 59% (card says it rests on only 334 complaints); Blinkit 36% no reason given | Top 5 themes by app as a heatmap table, darker = bigger share (same 3 months for every app); Zepto themes by month, with a theme picker; complaints analysed per app (sample size) |

"Lapsed" (shown as "went quiet") means the latest order came after a 30+ day gap. It is a churn proxy: the data cannot show who left for good.

**Data (`quickcommerce_churn.SemanticModel`)**
- 15 tables: one per CSV (two CSVs are loaded twice with different filters), plus `apps` (one row per app). Each notebook writes its CSVs in its last code cell. All of them are summaries, with no review text.
- Each table is loaded with the same 4 Power Query steps: read the CSV, use the first row as headers, set the column types, keep the columns used. A few tables have one more step:
  - `theme_share_by_app` keeps the 5 biggest themes; `risk_drivers` and `bundles` keep the top 5; `retention` keeps orders 1-40.
  - `complaints_by_month` keeps one theme and Sep-Nov 2026, so each complaint is counted once.
  - `zepto_theme_by_month` keeps Zepto, the one app with 12 full months.
  - `lapsed_by_cohort` and `lapsed_by_usual_gap` get an order column, `lapsed_by_early_gaps` gets a None/One/Two label and `ab_sample_size` a "2 points" label, so the bars sort in a sensible order instead of A-Z.
- 2 relationships: `apps` filters `theme_share_by_app` and `complaints_by_month`, so the App slicer and clicks work across both page 4 app charts. The 4 page 4 cards are set to ignore them (they always show fixed apps). Everything else: one table per visual.
- DAX measures:

| Measure | DAX | Used for |
| --- | --- | --- |
| Lapsed share | `DIVIDE(SUM(lapsed_by_cohort[lapsed_customers]), SUM(lapsed_by_cohort[customers]))` | Page 1 card |
| Customers / Lapsed with 10 or fewer orders | cohorts 4-5 and 6-10 ÷ all customers (or all lapsed customers) | Page 1 cards |
| Lapsed % | `DIVIDE(SUM(risk_deciles[lapsed_customers]), SUM(risk_deciles[customers]))` | Page 2 chart |
| Riskiest / Safest 10% lapse rate | `CALCULATE([Lapsed %], risk_deciles[decile] = 10)` (or 1) | Page 2 cards |
| Riskiest vs safest | `DIVIDE([Riskiest 10% lapse rate], [Safest 10% lapse rate])` | Page 2 card (4.0x) |
| LightGBM AUC | `CALCULATE(MAX(model_metrics[roc_auc]), model_metrics[model] = "LightGBM")` | Page 2 card |
| Lapse after day 20, Customers per group, Customers in total | from the A/B sample size table (2-point drop) | Page 3 cards |
| Daytime share | orders 09:00-18:00 ÷ all orders | Page 3 card |
| Instamart / Zepto / Blinkit support, Blinkit no reason | theme share for one app | Page 4 cards |
| Cohort, Gap, Decile, Early gap, Driver, Drop, Hour colour | `IF(<bar the story is about>, "#1F3A5F", "#D5DBE3")` | Bar colours: navy = highlighted, grey = the rest |

**Look:** one theme file (`StaticResources/RegisteredResources/quickcommerce_theme.json`) sets the style. It has a light grey page and white cards with a thin border. Headings and big numbers use Segoe UI Semibold, in navy. Navy for the point, grey for the rest. On page 4 each app has its brand colour: Blinkit yellow `#F7C948`, Instamart (Swiggy) orange `#FF5200`, Zepto purple `#950EDB`. The colour-blindness validator passes them apart; Blinkit yellow is light, so every bar keeps its number label. The Zepto theme lines use blue / teal (validated).

## Checks done

- **Numbers match the notebooks.** A DAX query on the refreshed model returned every big number:
  - page 1: 30.6% lapsed, 50.7% of customers with 10 or fewer orders, 71.2% of lapsed
  - page 2: 49.6% in the riskiest 10%, 12.5% in the safest 10% (3.98x, shown as 4.0x), AUC 0.656
  - page 3: 58.1% lapse after day 20, 9,615 per group, 19,230 in total
  - page 4: refund and support 59.0% / 46.5% / 23.3%; complaints analysed 20,832 / 6,646 / 334
- **Row counts:** the early-gap groups add up to 206,209 customers. There are 15 theme rows (5 themes × 3 apps) and 48 Zepto rows (4 themes × 12 months).
- **Every table refreshes** without errors.
- **Every report file is valid** against Microsoft's published Power BI JSON schemas.

## Screenshots and PDF

`screenshots/page1.png` … `page4.png` are captures of the report canvas in Power BI Desktop (10 Dec 2026), and `quickcommerce_churn.pdf` is those 4 images in one file. To redo them from Power BI itself: **File → Export → Export to PDF**.
