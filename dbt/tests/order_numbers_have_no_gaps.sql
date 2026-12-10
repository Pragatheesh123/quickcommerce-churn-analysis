-- mart_retention counts orders at N as users who reached N, which needs order numbers 1..max with none missing
select user_id
from {{ ref('stg_orders') }}
group by user_id
having count(*) <> max(order_number) or count(distinct order_number) <> count(*) or min(order_number) <> 1
