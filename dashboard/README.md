# Power BI dashboard

`quickcommerce_churn.pbip` is a **Power BI Project**: a normal Power BI report saved as text files instead of a single `.pbix`, so every change shows up in git.

## Open it

1. Double-click `quickcommerce_churn.pbip`. It was tested with Power BI Desktop 2.160 (Microsoft Store version).
2. Click **Home → Refresh**, then **Ctrl+S**. The project is stored in git without data (the saved copy in `.pbi/cache.abf` is not committed), so the first open is empty. The refresh loads the CSVs from `dashboard/data/`; saving keeps the data for the next open.
3. If the repo is not at `D:\projects\churn analysis`, refresh will fail. Fix it with **Transform data → Edit parameters → DataFolder** and point it at your `dashboard\data\` folder, ending with `\`.

## What is inside

The dashboard tells one story in 4 steps, one per page. Every page has the same layout, so a newcomer can read it without help:

- **Header bar (navy):** the step ("Step 1 of 4 · Who is leaving?") and the answer in one line.
- **Story panel on the left:** the question, what we found (2 bullets), what to do, and the limits in small print.
- **3 big numbers:** the proof behind the headline.
- **2 charts:** the bars the story is about are navy, the rest light grey, so the eye goes to the point.

| Page | Headline | Big numbers | Charts |
| --- | --- | --- | --- |
| 1. Who is leaving? | Half our customers have 10 or fewer orders, but they are 7 in 10 of those who go quiet | 30.6% went quiet; 51% of customers have 10 or fewer orders; 71% of those who went quiet do | Share lapsed by orders placed; share lapsed by usual days between orders |
| 2. Can we spot them early? | One long gap in the first 3 orders is the warning: it lifts the lapse rate from 24% to 41% | 49.6% in the riskiest 10%; 12.5% in the safest 10%; AUC 0.656 | Lapse rate by risk group; lapse rate by 30+ day gaps in the first 3 orders |
| 3. How do we test a fix? | Test a day-20 reminder before rolling it out: 9,615 customers per group | 58% lapse after day 20 with no order; 9,615 customers per group; 19,230 in total | Customers needed per group for a 1, 2 or 3 point drop; the test design (who, treatment, control, metric, guardrail, size, decision) |
| 4. Why do Indian users complain? | Refunds and support are the top complaint on Zepto, Blinkit and Instamart | Refund and support share, Sep-Nov 2026: Instamart 59%, Zepto 47%, Blinkit 23% | Top 5 themes by app (same 3 months for every app); Zepto themes by month, with a slicer to pick the themes |

"Lapsed" (shown as "went quiet") means the latest order came after a 30+ day gap. It is a churn proxy: the data cannot show who left for good.

**Data (`quickcommerce_churn.SemanticModel`)**
- 8 tables, one per CSV. Each notebook writes its CSVs in its last code cell. All of them are summaries, with no review text.
- Each table is loaded with the same 4 Power Query steps: read the CSV, use the first row as headers, set the column types, keep the columns used. A few tables have one more step:
  - `theme_share_by_app` keeps the 5 biggest themes.
  - `zepto_theme_by_month` keeps Zepto, the one app with 12 full months.
  - `lapsed_by_cohort` and `lapsed_by_usual_gap` get an order column, `lapsed_by_early_gaps` gets a None/One/Two label and `ab_sample_size` a "2 points" label, so the bars sort in a sensible order instead of A-Z.
- No relationships. Each visual uses one table. The page 4 slicer filters the Zepto line chart, which uses the same table.
- DAX measures:

| Measure | DAX | Used for |
| --- | --- | --- |
| Lapsed share | `DIVIDE(SUM(lapsed_by_cohort[lapsed_customers]), SUM(lapsed_by_cohort[customers]))` | Page 1 card |
| Customers / Lapsed with 10 or fewer orders | cohorts 4-5 and 6-10 ÷ all customers (or all lapsed customers) | Page 1 cards |
| Lapsed % | `DIVIDE(SUM(risk_deciles[lapsed_customers]), SUM(risk_deciles[customers]))` | Page 2 chart |
| Riskiest / Safest 10% lapse rate | `CALCULATE([Lapsed %], risk_deciles[decile] = 10)` (or 1) | Page 2 cards |
| LightGBM AUC | `CALCULATE(MAX(model_metrics[roc_auc]), model_metrics[model] = "LightGBM")` | Page 2 card |
| Lapse after day 20, Customers per group, Customers in total | from the A/B sample size table (2-point drop) | Page 3 cards |
| Instamart / Zepto / Blinkit support | refund and support share for one app | Page 4 cards |
| Cohort, Gap, Decile, Early gap, Drop colour | `IF(<bar the story is about>, "#1F3A5F", "#D5DBE3")` | Bar colours: navy = highlighted, grey = the rest |

**Look:** one theme file (`StaticResources/RegisteredResources/quickcommerce_theme.json`) sets the style. It has a light grey page and white cards with a thin border. Headings and big numbers use Segoe UI Semibold, in navy. The app colours on page 4 (Zepto blue, Blinkit teal, Instamart amber) were checked with a colour-blindness validator.

## Checks done

- **Numbers match the notebooks.** A DAX query on the refreshed model returned every big number:
  - page 1: 30.6% lapsed, 50.7% of customers with 10 or fewer orders, 71.2% of lapsed
  - page 2: 49.6% in the riskiest 10%, 12.5% in the safest 10%, AUC 0.656
  - page 3: 58.1% lapse after day 20, 9,615 per group, 19,230 in total
  - page 4: refund and support 59.0% / 46.5% / 23.3%
- **Row counts:** the early-gap groups add up to 206,209 customers. There are 15 theme rows (5 themes × 3 apps) and 48 Zepto rows (4 themes × 12 months).
- **Every table refreshes** without errors.
- **Every report file is valid** against Microsoft's published Power BI JSON schemas.

## To do (Pragatheesh)

1. After the refresh, click **File → Export → Export to PDF** and save as `dashboard/quickcommerce_churn.pdf`.
2. Save one screenshot per page as `dashboard/page1.png` … `page4.png`.
