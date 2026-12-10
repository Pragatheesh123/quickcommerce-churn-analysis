-- one row per order that has products (prior + train): basket size, reorders and items from 8 big departments
select
    op.order_id,
    count(*) as n_items,
    sum(op.reordered) as n_reordered,
    sum(case when p.department = 'produce' then 1 else 0 end) as n_produce,
    sum(case when p.department = 'dairy eggs' then 1 else 0 end) as n_dairy_eggs,
    sum(case when p.department = 'snacks' then 1 else 0 end) as n_snacks,
    sum(case when p.department = 'beverages' then 1 else 0 end) as n_beverages,
    sum(case when p.department = 'frozen' then 1 else 0 end) as n_frozen,
    sum(case when p.department = 'pantry' then 1 else 0 end) as n_pantry,
    sum(case when p.department = 'household' then 1 else 0 end) as n_household,
    sum(case when p.department = 'babies' then 1 else 0 end) as n_babies
from {{ ref('stg_order_products') }} op
join {{ ref('stg_products') }} p on op.product_id = p.product_id
group by op.order_id
