-- gap comes in as 15.0 and hour as 08 in the csv, so cast both to whole numbers
select
    order_id,
    user_id,
    eval_set,
    order_number,
    order_dow,
    cast(order_hour_of_day as integer) as order_hour_of_day,
    cast(days_since_prior_order as integer) as days_since_prior_order
from {{ source('raw', 'orders') }}
