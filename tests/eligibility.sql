select order_id from {{ ref('fct_orders') }}
where ((purchased_at is null or estimated_at is null or delivered_at is null or delivered_at<purchased_at or estimated_at<purchased_at or order_status<>'delivered') and on_time is not null)
or ((handed_at<purchased_at or handed_at>delivered_at) and (handoff_days is not null or transit_days is not null))
