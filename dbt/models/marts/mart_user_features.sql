-- one row per user
-- lapsed and latest_gap come from the latest order (this is the label)
-- every other column uses only the orders before it, so the model has no leakage
with latest as (
    select user_id, days_since_prior_order as latest_gap, is_lapse as lapsed
    from {{ ref('int_user_orders') }}
    where is_latest
),
prior_orders as (
    select o.user_id, o.order_number, o.user_total_orders, o.days_since_prior_order, o.order_hour_of_day, o.is_lapse,
        i.n_items, i.n_reordered, i.n_produce, i.n_dairy_eggs, i.n_snacks, i.n_beverages,
        i.n_frozen, i.n_pantry, i.n_household, i.n_babies
    from {{ ref('int_user_orders') }} o
    join {{ ref('int_order_items') }} i on o.order_id = i.order_id
    where not o.is_latest
)
select
    l.user_id,
    l.lapsed,
    l.latest_gap,
    count(*) as n_prior_orders,
    avg(p.days_since_prior_order) as avg_gap,
    avg(case when p.order_number >= p.user_total_orders - 3 then p.days_since_prior_order end) as avg_gap_last3,
    avg(case when p.order_number >= p.user_total_orders - 3 then p.days_since_prior_order end) - avg(p.days_since_prior_order) as gap_trend,
    max(case when p.order_number = p.user_total_orders - 1 then p.days_since_prior_order end) as last_prior_gap,
    sum(case when p.is_lapse then 1 else 0 end) as n_prior_lapses,
    avg(case when p.days_since_prior_order = 30 then 1.0 when p.days_since_prior_order < 30 then 0.0 end) as prior_lapse_share,
    avg(p.n_items) as avg_basket,
    sum(case when p.order_number > 1 then p.n_reordered end) / sum(case when p.order_number > 1 then p.n_items end) as reorder_rate,
    avg(p.order_hour_of_day) as avg_hour,
    sum(p.n_produce) / sum(p.n_items) as share_produce,
    sum(p.n_dairy_eggs) / sum(p.n_items) as share_dairy_eggs,
    sum(p.n_snacks) / sum(p.n_items) as share_snacks,
    sum(p.n_beverages) / sum(p.n_items) as share_beverages,
    sum(p.n_frozen) / sum(p.n_items) as share_frozen,
    sum(p.n_pantry) / sum(p.n_items) as share_pantry,
    sum(p.n_household) / sum(p.n_items) as share_household,
    sum(p.n_babies) / sum(p.n_items) as share_babies
from latest l
join prior_orders p on l.user_id = p.user_id
group by l.user_id, l.lapsed, l.latest_gap
