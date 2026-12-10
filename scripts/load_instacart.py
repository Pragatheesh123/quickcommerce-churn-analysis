# Loads the Instacart CSVs from data/raw into data/qc.duckdb (one table per CSV)
# Download the Kaggle files first and unzip them into data/raw/
import duckdb
import os

raw_folder = "data/raw"
tables = ["orders", "order_products__prior", "order_products__train", "products", "aisles", "departments"]

con = duckdb.connect("data/qc.duckdb")
con.execute("create schema if not exists raw")

for t in tables:
    path = os.path.join(raw_folder, t + ".csv")
    if not os.path.exists(path):
        print("missing file:", path)
        continue
    con.execute(f"create or replace table raw.{t} as select * from read_csv_auto('{path}')")
    rows = con.execute(f"select count(*) from raw.{t}").fetchone()[0]
    print(t, rows)

# quick checks - compare these with the sizes in PRD section 4
print("users:", con.execute("select count(distinct user_id) from raw.orders").fetchone()[0])
print(con.execute("select eval_set, count(*) from raw.orders group by eval_set order by eval_set").fetchall())
# first orders should be the only ones with a null gap
print("null gaps not on order 1:", con.execute("select count(*) from raw.orders where days_since_prior_order is null and order_number <> 1").fetchone()[0])

con.close()
