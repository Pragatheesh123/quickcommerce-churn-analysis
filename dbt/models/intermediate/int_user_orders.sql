-- every order, plus the user's total orders and two flags:
-- is_latest = the user's last order, is_lapse = the order came after a 30+ day gap
with totals as (
    select user_id, max(order_number) as user_total_orders
    from {{ ref('stg_orders') }}
    group by user_id
)
select
    o.*,
    t.user_total_orders,
    o.order_number = t.user_total_orders as is_latest,
    case when o.days_since_prior_order = 30 then true else false end as is_lapse
from {{ ref('stg_orders') }} o
join totals t on o.user_id = t.user_id
