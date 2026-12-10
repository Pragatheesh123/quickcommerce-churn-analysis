-- one row per order number N
-- order numbers run 1, 2, 3... with no gaps for every user (tested), so orders at N = users who reached N
select
    order_number,
    count(*) as users_reaching,
    count(*) / (select count(distinct user_id) from {{ ref('stg_orders') }}) as share_reaching,
    sum(case when days_since_prior_order = 30 then 1 else 0 end) as lapse_orders,
    avg(case when days_since_prior_order = 30 then 1.0 else 0 end) filter (where order_number > 1) as lapse_rate,
    median(days_since_prior_order) as median_gap
from {{ ref('stg_orders') }}
group by order_number
order by order_number
