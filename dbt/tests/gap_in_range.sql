-- fails if a gap is outside 0-30, or is null on any order other than the first
select *
from {{ ref('stg_orders') }}
where days_since_prior_order < 0
   or days_since_prior_order > 30
   or (days_since_prior_order is null and order_number <> 1)
   or (days_since_prior_order is not null and order_number = 1)
