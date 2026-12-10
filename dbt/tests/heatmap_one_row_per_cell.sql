-- fails if a department x day x hour cell appears twice, or the 'all' rows don't add up to every item
select department, order_dow, order_hour_of_day
from {{ ref('mart_demand_heatmap') }}
group by department, order_dow, order_hour_of_day
having count(*) > 1
union all
select 'all', -1, -1
where (select sum(n_items) from {{ ref('mart_demand_heatmap') }} where department = 'all')
   <> (select count(*) from {{ ref('stg_order_products') }})
