with orders as (
    select * from {{ ref('silver_orders_cleaned') }}
),
items as (
    select * from {{ ref('stg_order_items') }}
),
products as (
    select * from {{ ref('stg_products') }}
),
payments as (
    select 
        order_id,
        sum(payment_value) as total_payment_value,
        string_agg(distinct payment_type, ', ') as payment_methods
    from {{ ref('stg_payments') }}
    group by order_id
)

select
    i.order_id,
    i.order_item_id,
    o.customer_id,
    o.customer_unique_id,
    o.order_status,
    o.order_purchase_at,
    o.customer_city,
    o.customer_state,
    i.product_id,
    p.category_name as product_category,
    i.seller_id,
    i.price_amount,
    i.freight_amount,
    (i.price_amount + i.freight_amount) as total_item_amount,
    pay.total_payment_value,
    pay.payment_methods,
    o.is_delivered_on_time
from items i
inner join orders o on i.order_id = o.order_id
left join products p on i.product_id = p.product_id
left join payments pay on i.order_id = pay.order_id