select
    p.product_id,
    p.product_name,
    p.aisle_id,
    a.aisle,
    p.department_id,
    d.department
from {{ source('raw', 'products') }} p
left join {{ source('raw', 'aisles') }} a on p.aisle_id = a.aisle_id
left join {{ source('raw', 'departments') }} d on p.department_id = d.department_id
