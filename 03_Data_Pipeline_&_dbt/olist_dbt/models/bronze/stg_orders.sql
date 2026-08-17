select
    cast(order_id as string) as order_id,
    cast(customer_id as string) as customer_id,
    cast(order_status as string) as order_status,
    cast(order_purchase_timestamp as timestamp) as order_purchase_at,
    cast(order_approved_at as timestamp) as order_approved_at,
    cast(order_delivered_carrier_date as timestamp) as order_delivered_carrier_at,
    cast(order_delivered_customer_date as timestamp) as order_delivered_customer_at,
    cast(order_estimated_delivery_date as timestamp) as order_estimated_delivery_at
from {{ source('bronze_sources', 'raw_orders') }}