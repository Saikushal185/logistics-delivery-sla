-- Typed, validated orders. Only delivered orders carry a delivery date.
select
    order_id,
    customer_state,
    cast(order_purchase_ts as timestamp)            as purchased_at,
    try_cast(order_delivered_ts as timestamp)       as delivered_at,
    cast(order_estimated_delivery_ts as timestamp)  as estimated_at
from read_csv_auto('data/orders.csv', header=true)
