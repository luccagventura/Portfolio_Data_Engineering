with orders as (
    select * from {{ ref('stg_orders') }}
),
customers as (
    select * from {{ ref('stg_customers') }}
)

select
    o.order_id,
    o.customer_id,
    c.customer_unique_id,
    o.order_status,
    o.order_purchase_at,
    o.order_approved_at,
    o.order_delivered_customer_at,
    o.order_estimated_delivery_at,
    c.city_name as customer_city,
    c.state_code as customer_state,
    date_diff(date(o.order_delivered_customer_at), date(o.order_purchase_at), day) as actual_delivery_days,
    date_diff(date(o.order_estimated_delivery_at), date(o.order_purchase_at), day) as estimated_delivery_days,
    case 
        when date(o.order_delivered_customer_at) <= date(o.order_estimated_delivery_at) then true
        when o.order_delivered_customer_at is null then null
        else false
    end as is_delivered_on_time
from orders o
left join customers c on o.customer_id = c.customer_id