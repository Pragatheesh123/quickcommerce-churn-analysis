-- fails if a review is outside the collection window (1 Dec 2025 to the collection time)
-- or if any column in stg_reviews looks like it holds a person's name
select review_id as problem
from {{ ref('stg_reviews') }}
where review_date < '2025-12-01' or review_date > collected_at
union all
select column_name
from information_schema.columns
where table_name = 'stg_reviews' and (lower(column_name) like '%name%' or lower(column_name) like '%user%' or lower(column_name) like '%image%')
