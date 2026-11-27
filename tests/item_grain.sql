select order_id,item_no from {{ ref('stg_order_items') }} group by all having count(*)>1 or item_no is null or order_id is null
