with source_data as (
    select
        customer_unique_id,
        order_id,
        cast(order_purchase_at as date) as order_date,
        price_amount
    from {{ ref('obt_sales_performance') }}
    where order_status = 'delivered'
),

-- 1. Agregação das métricas RFM por cliente único
rfm_metrics as (
    select
        customer_unique_id,
        date_diff(
            (select max(order_date) from source_data),
            max(order_date),
            day
        ) as recency_days,
        count(distinct order_id) as frequency_orders,
        sum(price_amount) as monetary_value
    from source_data
    group by customer_unique_id
),

-- 2. Pontuação (Scores de 1 a 4 com NTILE)
rfm_scores as (
    select
        customer_unique_id,
        recency_days,
        frequency_orders,
        monetary_value,
        ntile(4) over (order by recency_days desc) as r_score,
        ntile(4) over (order by frequency_orders asc) as f_score,
        ntile(4) over (order by monetary_value asc) as m_score
    from rfm_metrics
)

-- 3. Regra de Negócio para Classificação do Segmento
select
    customer_unique_id,
    recency_days,
    frequency_orders,
    monetary_value,
    r_score,
    f_score,
    m_score,
    case
        when r_score >= 3 and (f_score + m_score) >= 6 then 'Champions'
        when r_score >= 3 and (f_score + m_score) >= 4 then 'Loyal Customers'
        when r_score >= 2 and (f_score + m_score) >= 3 then 'At Risk'
        else 'Lost Customers'
    end as customer_segment
from rfm_scores