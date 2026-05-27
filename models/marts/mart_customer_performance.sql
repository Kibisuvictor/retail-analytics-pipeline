-- mart_customer_performance
-- Customer-level lifetime value and order behaviour summary.

with orders as (
    select * from {{ ref('fct_orders') }}
    where order_status = 'completed'
),

customers as (
    select
        customer_key,
        customer_id,
        full_name,
        country,
        acquisition_channel,
        customer_segment,
        registration_date
    from {{ ref('dim_customer') }}
),

agg as (
    select
        o.customer_key,
        count(distinct o.order_key)             as total_orders,
        sum(o.total_amount)                     as lifetime_value,
        avg(o.total_amount)                     as avg_order_value,
        sum(o.item_count)                       as total_items_bought,
        min(o.order_date)                       as first_order_date,
        max(o.order_date)                       as last_order_date,
        -- days between first and last order (tenure)
        extract(day from (max(o.order_date) - min(o.order_date)))::int
    as order_tenure_days,
        -- promo usage rate
        round(
            sum(case when o.promo_code <> 'NO_PROMO' then 1 else 0 end)::numeric
            / count(distinct o.order_key) * 100
        , 2)                                    as promo_usage_pct
    from orders o
    group by o.customer_key
),

final as (
    select
        c.customer_key,
        c.customer_id,
        c.full_name,
        c.country,
        c.acquisition_channel,
        c.customer_segment,
        c.registration_date,
        a.total_orders,
        a.lifetime_value,
        a.avg_order_value,
        a.total_items_bought,
        a.first_order_date,
        a.last_order_date,
        a.order_tenure_days,
        a.promo_usage_pct
    from customers c
    inner join agg a on c.customer_key = a.customer_key
)

select * from final
