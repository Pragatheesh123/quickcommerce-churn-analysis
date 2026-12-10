-- every order with the user's total orders and two flags:
-- is_latest = the user's last order (train/test), is_lapse = came after a 30+ day gap
select
    o.*,
    max(order_number) over (partition by user_id) as user_total_orders,
    order_number = max(order_number) over (partition by user_id) as is_latest,
    coalesce(days_since_prior_order = 30, false) as is_lapse
from {{ ref('stg_orders') }} o
