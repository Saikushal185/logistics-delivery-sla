-- Independent raw-order reconciliation, with no customer or item join.
with raw as (
    select * from read_csv('raw/olist_orders_dataset.csv', all_varchar=true)
    where order_status='delivered' and order_delivered_customer_date::timestamp >= order_purchase_timestamp::timestamp
    and order_estimated_delivery_date::timestamp >= order_purchase_timestamp::timestamp
)
select count(*) as eligible, count(*) filter(where order_delivered_customer_date::date > order_estimated_delivery_date::date) as late from raw
