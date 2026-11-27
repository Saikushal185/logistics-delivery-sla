select 1 where (select count(*) from {{ ref('stg_orders') }}) <> (select count(*) from {{ ref('fct_orders') }})
or (select count(*) from {{ ref('stg_order_items') }}) <> (select sum(n_items) from {{ ref('fct_orders') }})
or (select count(on_time) from {{ ref('fct_orders') }}) <> (select sum(eligible) from {{ ref('delivery_by_state') }})
