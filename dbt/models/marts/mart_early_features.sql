-- one row per user: features from the first 3 orders only (every user has 4+ orders)
-- lapsed comes from the latest order, which is always after order 3, so there is no leakage
with latest as (
    select user_id, is_lapse as lapsed
    from {{ ref('int_user_orders') }}
    where is_latest
),
first3 as (
    select o.user_id, o.order_number, o.days_since_prior_order, o.order_hour_of_day,
        i.n_items, i.n_reordered, i.n_produce, i.n_dairy_eggs, i.n_snacks, i.n_beverages,
        i.n_frozen, i.n_pantry, i.n_household, i.n_babies
    from {{ ref('int_user_orders') }} o
    join {{ ref('int_order_items') }} i on o.order_id = i.order_id
    where o.order_number <= 3
)
select
    l.user_id,
    l.lapsed,
    count(*) as n_orders_used,
    max(case when f.order_number = 2 then f.days_since_prior_order end) as gap_1_to_2,
    max(case when f.order_number = 3 then f.days_since_prior_order end) as gap_2_to_3,
    sum(case when f.days_since_prior_order = 30 then 1 else 0 end) as early_lapses,
    avg(f.n_items) as avg_basket,
    sum(case when f.order_number > 1 then f.n_reordered end) / sum(case when f.order_number > 1 then f.n_items end) as reorder_rate,
    avg(f.order_hour_of_day) as avg_hour,
    sum(f.n_produce) / sum(f.n_items) as share_produce,
    sum(f.n_dairy_eggs) / sum(f.n_items) as share_dairy_eggs,
    sum(f.n_snacks) / sum(f.n_items) as share_snacks,
    sum(f.n_beverages) / sum(f.n_items) as share_beverages,
    sum(f.n_frozen) / sum(f.n_items) as share_frozen,
    sum(f.n_pantry) / sum(f.n_items) as share_pantry,
    sum(f.n_household) / sum(f.n_items) as share_household,
    sum(f.n_babies) / sum(f.n_items) as share_babies
from latest l
join first3 f on l.user_id = f.user_id
group by l.user_id, l.lapsed
