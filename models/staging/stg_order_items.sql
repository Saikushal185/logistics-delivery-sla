{% if var('dataset', 'demo') == 'olist' %}
select order_id, order_item_id::integer as item_no, price::double as price,
    freight_value::double as freight_value, null::double as distance_km
from read_csv('raw/olist_order_items_dataset.csv', all_varchar=true)
{% else %}
select order_id, row_number() over(partition by order_id) as item_no, price::double as price,
    freight_value::double as freight_value, distance_km::double as distance_km
from read_csv('data/order_items.csv', all_varchar=true)
{% endif %}
