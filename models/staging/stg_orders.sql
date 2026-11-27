{% if var('dataset', 'demo') == 'olist' %}
select o.order_id, c.customer_state, o.order_status,
    cast(order_purchase_timestamp as timestamp) as purchased_at,
    cast(order_delivered_carrier_date as timestamp) as handed_at,
    cast(order_delivered_customer_date as timestamp) as delivered_at,
    cast(order_estimated_delivery_date as timestamp) as estimated_at
from read_csv('raw/olist_orders_dataset.csv', all_varchar=true) o
left join read_csv('raw/olist_customers_dataset.csv', all_varchar=true) c using(customer_id)
{% else %}
select order_id, customer_state, if(order_delivered_ts is null,'open','delivered') as order_status,
    cast(order_purchase_ts as timestamp) as purchased_at, null::timestamp as handed_at,
    cast(order_delivered_ts as timestamp) as delivered_at, cast(order_estimated_delivery_ts as timestamp) as estimated_at
from read_csv('data/orders.csv', all_varchar=true)
{% endif %}
