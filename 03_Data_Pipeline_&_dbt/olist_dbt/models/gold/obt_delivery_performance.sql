with source_data as (
    select
        order_id,
        customer_id,
        customer_unique_id,
        customer_state,
        customer_city,
        seller_id,
        order_status,
        order_purchase_at,
        coalesce(is_delivered_on_time, false) as is_delivered_on_time,
        price_amount,
        freight_amount
    from {{ ref('obt_sales_performance') }}
)

select
    order_id,
    customer_id,
    customer_unique_id,
    customer_state,
    customer_city,
    seller_id,
    order_status,
    order_purchase_at,
    is_delivered_on_time,
    -- Métricas Agregadas
    count(distinct order_id) over (partition by customer_state) as total_orders_by_state,
    sum(price_amount) as total_order_price,
    sum(freight_amount) as total_order_freight
from source_data
group by
    order_id,
    customer_id,
    customer_unique_id,
    customer_state,
    customer_city,
    seller_id,
    order_status,
    order_purchase_at,
    is_delivered_on_time