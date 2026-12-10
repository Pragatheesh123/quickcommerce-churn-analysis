# Power BI dashboard

`quickcommerce_churn.pbip` is a **Power BI Project**: a normal Power BI report saved as text files instead of a single `.pbix`, so every change shows up in git.

## Open it

1. Double-click `quickcommerce_churn.pbip`. It was tested with Power BI Desktop 2.160 (Microsoft Store version).
2. Click **Home → Refresh**. The project is stored without data, and the refresh loads the CSVs from `dashboard/data/`.
3. If the repo is not at `D:\projects\churn analysis`, refresh will fail. Fix it with **Transform data → Edit parameters → DataFolder** and point it at your `dashboard\data\` folder, ending with `\`.

## What is inside

The dashboard tells one story in 4 steps, one per page. Every page has the same layout, so a newcomer can read it without help:

- **Header bar:** the step ("Step 1 of 4 · Who is leaving?") and the answer in one line.
- **Story panel on the left:** the question, what we found (3 bullets), and what to do. Someone who reads only this panel gets the whole page.
- **3 big numbers:** the proof behind the headline.
- **2 charts:** the bars the story is about are indigo, the rest grey, so the eye goes to the point.

| Page | Headline | Big numbers | Charts |
| --- | --- | --- | --- |
| 1. Who is leaving? | Customers leave early: 7 in 10 who lapse had placed 10 orders or fewer | 206,209 customers; 30.6% lapsed; 71% of lapsed had 10 or fewer orders | Share lapsed by orders placed; share lapsed by usual days between orders |
| 2. Can we spot them early? | Yes: the riskiest 10% the model flags lapse at twice the average rate | 61% lapse rate in the riskiest 10%; 31% average; AUC 0.765 | Actual lapse rate by risk group; top 5 reasons (SHAP) |
| 3. When and how to win them back? | Remind them at day 20, between 09:00 and 18:00, with a recipe bundle | 58% lapse after day 20 with no order; 72% of orders 09:00-18:00; 9,615 customers per A/B group | Share of orders by hour; top 8 bundles |
| 4. Why do Indian users complain? | Refunds and support are the top complaint on Zepto, Blinkit and Instamart | Refund and support share: Instamart 57%, Zepto 45%, Blinkit 24% | Top 5 themes by app; Zepto late delivery vs prices by month |

**Data (`quickcommerce_churn.SemanticModel`)**
- 11 tables, one per CSV. Each notebook writes its CSVs in its last code cell. All of them are summaries, with no review text.
- Each table is loaded with the same 4 Power Query steps: read the CSV, use the first row as headers, set the column types, keep the columns used. A few tables have one more step:
  - `bundles` keeps the first 8 rows, `risk_drivers` the first 5.
  - `theme_share_by_app` keeps the 5 biggest themes.
  - `zepto_theme_by_month` keeps Zepto (the one app with 12 full months) and 2 themes: late delivery and prices.
  - `lapsed_by_cohort` and `lapsed_by_usual_gap` get an order column, so the bars sort 4-5, 6-10, 11-20 instead of A-Z.
- No relationships. Each visual uses one table.
- DAX measures:

| Measure | DAX | Used for |
| --- | --- | --- |
| All customers | `SUM(segments[customers])` | Page 1 card |
| Lapsed share | `DIVIDE([Lapsed customers], [All customers])` | Page 1 card |
| Lapsed with 10 or fewer orders | lapsed customers in cohorts 4-5 and 6-10 ÷ all lapsed customers | Page 1 card |
| Lapsed % | `DIVIDE(SUM(risk_deciles[lapsed_customers]), SUM(risk_deciles[customers]))` | Page 2 chart and card |
| Riskiest 10% lapse rate | `CALCULATE([Lapsed %], risk_deciles[decile] = 10)` | Page 2 card |
| LightGBM AUC | `CALCULATE(MAX(model_metrics[roc_auc]), model_metrics[model] = "LightGBM")` | Page 2 card |
| Share of orders, Daytime share | orders in an hour (or 09:00-17:59) ÷ all orders | Page 3 chart and card |
| Lapse after day 20, Customers per group | from the A/B sample size table (2-point drop) | Page 3 cards |
| Instamart / Zepto / Blinkit support | refund and support share for one app | Page 4 cards |
| Cohort, Gap, Decile, Driver, Hour colour | `IF(<bar the story is about>, "#4F46E5", "#CBD5E1")` | Bar colours: indigo = highlighted, grey = the rest |

**Look:** one theme file (`StaticResources/RegisteredResources/quickcommerce_theme.json`) sets the style: grey page, white cards with rounded corners, big indigo numbers, no hover buttons. On page 4 each app has its own colour: Zepto purple, Blinkit green, Instamart orange.

## Checks done

- **Numbers match the notebooks.** A DAX query on the refreshed model returned every big number: 206,209 customers, 30.6% lapsed, 71.2% of lapsed with 10 or fewer orders, 61.3% in the riskiest 10%, 30.6% average, AUC 0.765, 58.1% after day 20, 71.6% daytime, 9,615 per group, refund and support 56.9% / 45.3% / 23.6%.
- **Row counts:** 24 Zepto rows (2 themes × 12 months), 8 bundles, 5 drivers, 15 theme rows (5 themes × 3 apps).
- **Every table refreshes** without errors.
- **Every report file is valid** against Microsoft's published Power BI JSON schemas.
- Every story-panel number was copied from the CSVs in `dashboard/data/`.

## To do (Pragatheesh)

1. After the refresh, click **File → Export → Export to PDF** and save as `dashboard/quickcommerce_churn.pdf`.
2. Save one screenshot per page as `dashboard/page1.png` … `page4.png`.
