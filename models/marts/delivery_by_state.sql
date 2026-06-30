-- Delivery performance and freight economics by customer state.
select
    customer_state,
    count(*)                                              as orders,
    round(100.0 * avg(on_time), 1)                        as on_time_pct,
    round(avg(delivery_days), 1)                          as avg_delivery_days,
    round(avg(days_vs_estimate), 1)                       as avg_days_vs_estimate,
    round(avg(freight), 2)                                as avg_freight,
    round(avg(freight / nullif(distance_km,0)) * 100, 3)  as freight_per_100km
from {{ ref('fct_orders') }}
where delivered_at is not null
group by 1
order by on_time_pct asc
