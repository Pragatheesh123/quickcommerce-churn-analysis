# AI work log

| Date | Step | AI tool | What AI drafted | Time (actual) | Time estimate without AI | What AI got wrong | How I caught it |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 2026-12-10 | Week 1 setup | Claude Code (VS Code) | Repo structure, .gitignore, requirements, load_instacart.py, collect_reviews.py, dbt staging models + tests, README skeleton | | | | |
| 2026-12-10 | Week 1 load + dbt + reviews | Claude Code (VS Code) | Kaggle download, venv, ran load (counts match Kaggle), dbt build (18/18 pass), lapse-rule comparison, review collection | | | 1) First stg_orders did not cast `order_hour_of_day`, which DuckDB reads as text ('08'), so tests compared text to numbers. 2) dbt tests used the old style without `arguments:` (deprecation warning). 3) Review cap of 20k per app was too small for the 12-month window. | 1) Looked at the raw CSV header and ran `typeof()` in DuckDB. 2) dbt build warning. 3) Checked earliest review date per app after the run. |
| 2026-12-10 | Review rerun with 150k cap | Claude Code (VS Code) | Raised cap, reran collector, checked counts per month | | | Even 150k was not enough for Blinkit (about 40k reviews a month) | Counted reviews per app per month after the run |
