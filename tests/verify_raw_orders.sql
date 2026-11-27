-- An independent numerator and denominator. No customer or item join enters this calculation.
{% if var('dataset', 'demo') == 'olist' %}
with raw as (
    select count(*) as eligible,
        count(*) filter(where order_delivered_customer_date::date > order_estimated_delivery_date::date) as late
    from read_csv('raw/olist_orders_dataset.csv', all_varchar=true)
    where order_status='delivered'
      and order_delivered_customer_date::timestamp >= order_purchase_timestamp::timestamp
      and order_estimated_delivery_date::timestamp >= order_purchase_timestamp::timestamp
)
{% else %}
with raw as (
    select count(*) as eligible,
        count(*) filter(where order_delivered_ts::date > order_estimated_delivery_ts::date) as late
    from read_csv('data/orders.csv', all_varchar=true)
    where order_delivered_ts::timestamp >= order_purchase_ts::timestamp
      and order_estimated_delivery_ts::timestamp >= order_purchase_ts::timestamp
)
{% endif %}
select * from raw
except
select sum(eligible), sum(late) from {{ ref('delivery_by_state') }}
