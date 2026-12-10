# Power BI dashboard: build guide

The data is in `dashboard/data/`. Each notebook writes its tables there in its last code cell. All of them are summaries: no review text and no reviewer names. The only customer-level table is the 20 riskiest test customers, identified by their anonymous Instacart id.

**Rules for every page:**
- The page title states the finding, not the topic, so a manager gets it in 10 seconds.
- Use at most 4 visuals per page.
- Colours: blue `#257de0` (main / Zepto / Loyal), orange `#f47230` (Blinkit / Lapsed), aqua `#00b894` (Instamart), yellow `#f2a600`.
- Every number must come from these CSVs. Do not type numbers in by hand.

## Setup

1. Open Power BI Desktop and create a blank report.
2. Choose **Get data → Text/CSV** and load all 16 files from `dashboard/data/`.
3. In Power Query, check the column types:
   - Shares and rates are decimals.
   - `review_month` is a date.
   - Ids are whole numbers.
4. **Do not create relationships.** Each visual uses one table.
5. In Model view, set the format to **Percentage** for these columns: `share_reaching`, `lapse_rate`, `lapsed_share`, `avg_risk`, `precision_top10`, `recall_top10`.
6. Some columns are already 0-100, so give them **one decimal** and no % format: `share_pct`, `reorder_pct`, `complaint_pct`.

## Page 1: Retention & lapse

**Title:** "1 in 3 customers has lapsed, and most lapse in their first 10 orders"

| Visual | Table | Fields |
| --- | --- | --- |
| Card | segments | Sum of `customers` where segment = Lapsed (filter on the visual) |
| Clustered bar | lapsed_by_cohort | Axis `cohort`, value `lapsed_share`. Sort by cohort order: 4-5, 6-10, 11-20, 21-40, 41-100 |
| Line | retention | Axis `order_number`, value `lapse_rate` (filter order_number > 1) |
| Bar | segments | Axis `segment`, value `share_pct`, data labels on |

## Page 2: At-risk customers & reasons

**Title:** "The riskiest 10% lapse at twice the average rate, and timing is the reason"

| Visual | Table | Fields |
| --- | --- | --- |
| Column | risk_deciles | Axis `decile`. Value: a measure `Lapsed % = DIVIDE(SUM(risk_deciles[lapsed_customers]), SUM(risk_deciles[customers]))` |
| Bar | risk_drivers | Axis `driver`, value `mean_abs_shap`. Top N filter = 8 by `mean_abs_shap` |
| Table | model_metrics | All columns. Subtitle: "test set, 41,242 customers" |
| Table | top20_at_risk | `user_id`, `risk`, `n_prior_orders`, `avg_gap_last3`, `main_reason` |

## Page 3: Demand & bundles

**Title:** "7 in 10 orders arrive 09:00-18:00, and the best bundles are recipes"

| Visual | Table | Fields |
| --- | --- | --- |
| Matrix (heatmap) | orders_by_day_hour | Rows `order_dow`, columns `order_hour_of_day`, values `n_orders`. Use Conditional formatting → Background colour, white to blue |
| Matrix (heatmap) | department_hour_index | Rows `department`, columns `hour`, values `hour_index`. Same colour formatting |
| Table | bundles | `rank`, `product_a`, `product_b`, `n_customers`, `lift`. Top 10 by rank |
| Table | ab_sample_size | `drop_pts`, `n_per_arm`, `n_total`. Subtitle: "A/B test: designed, not run" |

## Page 4: India: reviews

**Title:** "Support and refunds are the top complaint on every app"

| Visual | Table | Fields |
| --- | --- | --- |
| Clustered bar | theme_share_by_app | Axis `theme`, legend `app_label`, value `share_pct`. Colours as above |
| Line | theme_share_by_month | Axis `review_month`, legend `theme`, value `share_pct`. Add a slicer on `app_label` set to Zepto |
| Table | review_counts | `app_label`, `reviews`, `complaints`, `complaint_pct` |
| Text box | none | "Shares among 1-2 star reviews, not all users. Keyword tagger; accuracy provisional until 100+ labels are hand-checked. 'Order cancelled' is an upper bound." |

## When it is built

1. Save the report as `dashboard/quickcommerce_churn.pbix`.
2. Export a PDF with **File → Export → PDF** and save it as `dashboard/quickcommerce_churn.pdf`.
3. Take one screenshot per page and save them as `dashboard/page1.png` to `dashboard/page4.png`. The README links to them.
4. Check every card and label against the notebook outputs before you publish.
