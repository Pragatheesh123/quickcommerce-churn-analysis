-- every user must be in mart_user_features, built from all orders except the latest one
select o.user_id
from (select user_id, count(*) as n_orders from {{ ref('stg_orders') }} group by user_id) o
left join {{ ref('mart_user_features') }} f on o.user_id = f.user_id
where f.user_id is null or f.n_prior_orders <> o.n_orders - 1
