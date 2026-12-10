# Quick-commerce churn analysis

Read PRD.md first. It is the single source of truth for scope, definitions and milestones.

## Rules
- Never invent numbers. Every number in the README, memo or dashboard must come from code that was run on the data. If it is not computed yet, write [TBD].
- After each analysis step, suggest at least one check (row counts, totals that must match, a hand-checked example).
- Add a row to docs/ai_work_log.md after every session: what AI drafted, what it got wrong, how it was caught.
- Do not change a definition in PRD section 5 without asking. Proposed definitions must be confirmed before use.
- Stick to Q1-Q6 (Q7, the price layer, was dropped in PRD v1.2 because the apps' terms forbid price collection). New ideas go to "Next steps" in the README, not into the code.
- Push back when a request goes against the PRD or adds scope. Do not just agree.

## Code style
- Plain top-to-bottom scripts and notebooks. Few or no custom functions, no classes, no type hints.
- Short comments, no decorative banners, no extra blank lines.
- Prefer DuckDB SQL over clever pandas. Every line should be easy to explain in an interview.
- SQL: use group by + join and `case when`. No window functions (`over (partition by ...)`), no `filter (where ...)`, no `coalesce` tricks.
- Python: only import what is needed. No pipelines, warning filters or helper wrappers; use a library's built-in option when it exists (e.g. LightGBM `pred_contrib=True` for SHAP).
- Charts: `plt.style.use('seaborn-v0_8-whitegrid')` and `ax.bar_label`, no hand-placed label offsets.

## Fixed definitions (Week 1)
- Lapse: an order with days_since_prior_order = 30 (the cap).
- Lapsed customer: the latest order (highest order_number, train/test included) came after a 30+ day gap.

## Data
- data/raw/ holds the Kaggle CSVs and Play Store reviews (data/raw/reviews/*.parquet). Git-ignored, never commit or publish it.
- data/qc.duckdb is built by scripts/load_instacart.py. Raw tables are in schema raw, dbt models in main.
- Reviews: never store reviewer names; review_id is hashed. Only aggregates and paraphrased examples go in docs.

## Commands (Windows, from repo root)
```
.venv\Scripts\activate
python scripts/load_instacart.py
python scripts/collect_reviews.py
cd dbt
dbt build --profiles-dir .
```
dbt build must pass before committing changes to dbt models.
