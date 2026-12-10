-- prior and train rows together, with a column saying which set they came from
select order_id, product_id, add_to_cart_order, reordered, 'prior' as eval_set
from {{ source('raw', 'order_products__prior') }}
union all
select order_id, product_id, add_to_cart_order, reordered, 'train' as eval_set
from {{ source('raw', 'order_products__train') }}
