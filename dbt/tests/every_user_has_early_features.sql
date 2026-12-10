-- every user must be in mart_early_features, and the label must match the latest order
select o.user_id
from {{ ref('int_user_orders') }} o
left join {{ ref('mart_early_features') }} f on o.user_id = f.user_id
where o.is_latest and (f.user_id is null or f.lapsed <> o.is_lapse)
