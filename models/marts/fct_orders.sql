with items as (
    select order_id, sum(price) as order_value, sum(freight_value) as freight,
        avg(distance_km) as distance_km, count(*) as n_items
    from {{ ref('stg_order_items') }} group by order_id
)
select o.*, '{{ "olist" if var("dataset","demo") == "olist" else "demo" }}' as dataset,
    date_trunc('month', purchased_at) as purchase_month,
    date_diff('day', purchased_at, delivered_at) as delivery_days,
    date_diff('day', estimated_at, delivered_at) as days_vs_estimate,
    case when order_status='delivered' and delivered_at >= purchased_at and estimated_at >= purchased_at
        then (days_vs_estimate <= 0)::int end as on_time,
    (delivered_at is null)::int as undelivered,
    case when handed_at between purchased_at and delivered_at then epoch(handed_at-purchased_at)/86400 end as handoff_days,
    case when handed_at between purchased_at and delivered_at then epoch(delivered_at-handed_at)/86400 end as transit_days,
    i.order_value, i.freight, i.distance_km, i.n_items
from {{ ref('stg_orders') }} o left join items i using(order_id)
