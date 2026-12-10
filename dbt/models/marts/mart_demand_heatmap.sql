-- one row per department x day x hour, plus department = 'all' for every department together
-- n_orders = orders with at least one item from the department, n_items = items sold
-- demand_index = items in this cell / the department's average items per cell (1.0 = an average hour)
with items as (
    select o.order_id, o.order_dow, o.order_hour_of_day, p.department
    from {{ ref('stg_order_products') }} op
    join {{ ref('stg_orders') }} o on op.order_id = o.order_id
    join {{ ref('stg_products') }} p on op.product_id = p.product_id
),
cells as (
    select department, order_dow, order_hour_of_day, count(distinct order_id) as n_orders, count(*) as n_items
    from items
    group by department, order_dow, order_hour_of_day
    union all
    select 'all' as department, order_dow, order_hour_of_day, count(distinct order_id) as n_orders, count(*) as n_items
    from items
    group by order_dow, order_hour_of_day
),
dept_avg as (
    select department, sum(n_items) / (7 * 24) as avg_items
    from cells
    group by department
)
select c.*, c.n_items / d.avg_items as demand_index
from cells c
join dept_avg d on c.department = d.department
