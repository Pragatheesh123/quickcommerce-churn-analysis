-- Play Store reviews from the parquet files (one per app), saved as a table
-- app_label: Zepto, Blinkit, or Instamart (Swiggy reviews that mention instamart/grocer); other Swiggy reviews get null
{{ config(materialized='table') }}
select
    review_id,
    app,
    case when app = 'zepto' then 'Zepto'
         when app = 'blinkit' then 'Blinkit'
         when regexp_matches(lower(text), 'instamart|grocer') then 'Instamart'
         end as app_label,
    rating,
    text,
    cast(date as timestamp) as review_date,
    date_trunc('month', cast(date as timestamp)) as review_month,
    app_version,
    thumbs_up_count,
    case when rating <= 2 then true else false end as is_complaint,
    case when regexp_matches(text, '[ऀ-ॿ]') then true else false end as is_hindi_script,
    collected_at
from read_parquet('../data/raw/reviews/*.parquet')
