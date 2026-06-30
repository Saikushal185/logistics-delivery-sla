-- Monthly on-time SLA trend.
select
    purchase_month,
    count(*)                        as orders,
    round(100.0 * avg(on_time), 1)  as on_time_pct,
    round(avg(delivery_days), 1)    as avg_delivery_days
from {{ ref('fct_orders') }}
where delivered_at is not null
group by 1
order by 1
