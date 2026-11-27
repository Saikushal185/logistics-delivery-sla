select purchase_month, count(on_time) as orders, 100*avg(on_time) as on_time_pct,
avg(delivery_days) filter(where on_time is not null) as avg_delivery_days
from {{ ref('fct_orders') }} group by purchase_month order by purchase_month
