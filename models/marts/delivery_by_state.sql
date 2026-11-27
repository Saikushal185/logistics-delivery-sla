with grouped as (
    select customer_state, count(on_time) as eligible, count(*) filter(where on_time=0) as late,
        late::double/nullif(eligible,0) as late_rate,
        median(days_vs_estimate) filter(where on_time=0) as median_days_late,
        count(handoff_days) filter(where on_time=0) as measured_late,
        median(handoff_days) filter(where on_time=0) as median_handoff_days,
        median(transit_days) filter(where on_time=0) as median_transit_days
    from {{ ref('fct_orders') }} group by customer_state
)
select *, dense_rank() over(order by late desc) as count_rank,
    dense_rank() over(order by late_rate desc nulls last) as rate_rank from grouped
