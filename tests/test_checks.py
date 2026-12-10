# Checks on the built data and the published files. Run from the repo root: pytest
# Needs data/qc.duckdb (load script + dbt build) and the notebooks run once
import glob
import duckdb
import pandas as pd
con = duckdb.connect('data/qc.duckdb', read_only=True)

def test_row_counts_match_kaggle():
    assert con.execute('select count(*) from raw.orders').fetchone()[0] == 3421083
    assert con.execute('select count(distinct user_id) from raw.orders').fetchone()[0] == 206209

def test_one_feature_row_per_customer():
    rows, users = con.execute('select count(*), count(distinct user_id) from mart_user_features').fetchone()
    assert rows == users == 206209

def test_lapsed_count_matches_readme():
    assert con.execute('select sum(case when lapsed then 1 else 0 end) from mart_user_features').fetchone()[0] == 63186

def test_early_features_one_row_per_customer_same_label():
    rows, users, lapsed = con.execute('select count(*), count(distinct user_id), sum(case when lapsed then 1 else 0 end) from mart_early_features').fetchone()
    assert rows == users == 206209
    assert lapsed == 63186

def test_segments_add_up_to_all_customers():
    segments = pd.read_csv('dashboard/data/segments.csv')
    assert segments['customers'].sum() == 206209

def test_no_review_text_published():
    # no dashboard table has a text column, and no complaint text from the mart appears in a notebook
    for path in glob.glob('dashboard/data/*.csv'):
        assert 'text' not in pd.read_csv(path).columns, path
    sample = con.execute("select text from stg_reviews where is_complaint and length(text) >= 60 order by hash(review_id) limit 200").df()['text']
    notebooks = ''
    for path in glob.glob('notebooks/*.ipynb'):
        notebooks += open(path, encoding='utf-8').read()
    for t in sample:
        assert t[:60] not in notebooks
