select
    order_id,
    product_category,
    cast(price as double)         as price,
    cast(freight_value as double) as freight_value,
    cast(distance_km as double)   as distance_km
from read_csv_auto('data/order_items.csv', header=true)
