# Power BI dashboard

`quickcommerce_churn.pbip` is a **Power BI Project**: a normal Power BI report saved as text files instead of a single `.pbix`, so every change shows up in git.

## Open it

1. Double-click `quickcommerce_churn.pbip`. It was tested with Power BI Desktop 2.160 (Microsoft Store version).
2. Click **Home → Refresh**. The project is stored without data, and the refresh loads the CSVs from `dashboard/data/`.
3. If the repo is not at `D:\projects\churn analysis`, refresh will fail. Fix it with **Transform data → Edit parameters → DataFolder** and point it at your `dashboard\data\` folder, ending with `\`.

## What is inside

**Data (`quickcommerce_churn.SemanticModel`)**
- 14 tables, one per CSV. Each notebook writes its CSVs in its last code cell. All of them are summaries, with no review text.
- Each table is loaded with the same 4 Power Query steps: read the CSV, use the first row as headers, set the column types, keep the columns used. A few tables have one more step:
  - `bundles` and `risk_drivers`: keep the first 10 rows.
  - `zepto_theme_by_month`: keep Zepto only, the one app with 12 full months.
  - `lapsed_by_cohort`: add a `cohort_order` column, so the cohorts sort 4-5, 6-10, 11-20 instead of A-Z.
- No relationships. Each visual uses one table.
- 5 DAX measures:

| Measure | DAX | Used for |
| --- | --- | --- |
| All customers | `SUM(segments[customers])` | Page 1 card |
| Lapsed customers | `CALCULATE(SUM(segments[customers]), segments[segment] = "Lapsed")` | Page 1 card |
| Lapsed share | `DIVIDE([Lapsed customers], [All customers])` | Page 1 card |
| Lapsed % | `DIVIDE(SUM(risk_deciles[lapsed_customers]), SUM(risk_deciles[customers]))` | Page 2 decile chart |
| Heat colour | `SWITCH` on the demand index: 5 shades of indigo, darker = busier | Page 3 heatmap cell colours |

**Report (`quickcommerce_churn.Report`)**: 4 pages. Each page title states the finding, so a manager gets it in 10 seconds.

**Look:** one theme file (`StaticResources/RegisteredResources/quickcommerce_theme.json`) sets the whole style:
- an indigo, teal and amber palette
- a light grey page, with each visual on a white card with rounded corners and a soft shadow
- big indigo numbers on the cards
- no hover buttons on the visuals

Each page starts with a dark header bar: the finding in white, and the data source underneath. On the reviews page each app has its own colour: Zepto purple, Blinkit green, Instamart orange.

| Page | Title | Visuals |
| --- | --- | --- |
| Retention & lapse | 1 in 3 customers has lapsed, and most lapse in their first 10 orders | 3 cards; lapsed share by total orders; lapse rate by order number; RFM segments |
| At-risk customers & reasons | The riskiest 10% lapse at twice the average rate, and timing is the reason | Lapsed % by risk decile; top 10 SHAP drivers; model scores; 20 riskiest test customers |
| Demand & bundles | 7 in 10 orders arrive 09:00-18:00, and the best bundles are recipes | Day × hour heatmap; department lines by hour; top 10 bundles; A/B sample sizes |
| India: reviews | Support and refunds are the top complaint on every app | Theme share by app; Zepto themes by month; review counts; a note on limits |

## Checks done

- **Numbers match the notebooks.** DAX queries on the refreshed model returned the same values:
  - 206,209 customers, 63,186 lapsed (30.6%)
  - lapsed share by cohort from 47.1% to 2.4%
  - risk deciles from 1.4% to 61.3%
  - refund and support at 45.3% / 56.9% / 23.6%
  - 3,346,083 orders in the heatmap
  - AUC 0.754 / 0.765
- **Every table refreshes** without errors.
- **Every report file is valid** against Microsoft's published Power BI JSON schemas.

## To do (Pragatheesh)

1. After the refresh, click **File → Export → Export to PDF** and save as `dashboard/quickcommerce_churn.pdf`.
2. Save one screenshot per page as `dashboard/page1.png` … `page4.png`.
