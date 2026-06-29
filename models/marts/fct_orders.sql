-- One row per order with delivery performance metrics.
with items as (
    select order_id,
           sum(price)         as order_value,
           sum(freight_value) as freight,
           avg(distance_km)   as distance_km,
           count(*)           as n_items
    from {{ ref('stg_order_items') }}
    group by 1
)
select
    o.order_id,
    o.customer_state,
    o.purchased_at,
    o.delivered_at,
    o.estimated_at,
    date_trunc('month', o.purchased_at)                       as purchase_month,
    date_diff('day', o.purchased_at, o.delivered_at)          as delivery_days,
    date_diff('day', o.estimated_at, o.delivered_at)          as days_vs_estimate,
    case when o.delivered_at is null then null
         when o.delivered_at <= o.estimated_at then 1 else 0 end as on_time,
    case when o.delivered_at is null then 1 else 0 end          as undelivered,
    i.order_value, i.freight, i.distance_km, i.n_items
from {{ ref('stg_orders') }} o
left join items i using (order_id)
