-- stg_orders
-- Casts amounts and timestamps, standardises status and channel values.

with source as (
    select * from {{ source('raw', 'orders') }}
),

cleaned as (
    select
        order_id,
        customer_id,
        store_id,
        order_date::timestamp                   as order_date,
        order_date::date                        as order_date_day,
        lower(order_status)                     as order_status,
        lower(channel)                          as channel,
        -- treat NULL promo as 'no_promo' for easier filtering
        coalesce(upper(promo_code), 'NO_PROMO') as promo_code,
        subtotal::numeric(12,2)                 as subtotal,
        discount_amount::numeric(12,2)          as discount_amount,
        shipping_cost::numeric(8,2)             as shipping_cost,
        total_amount::numeric(12,2)             as total_amount
    from source
)

select * from cleaned
