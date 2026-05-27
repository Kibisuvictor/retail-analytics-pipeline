-- fct_orders
-- Grain: one row per order (order header level).
-- Incremental on order_date — new and updated orders appended daily.
-- Joins staging orders + payments + all dimension surrogate keys.

{{
    config(
        materialized        = 'incremental',
        unique_key          = 'order_key',
        incremental_strategy= 'delete+insert'
    )
}}

with orders as (
    select * from {{ ref('stg_orders') }}

    {% if is_incremental() %}
    -- only process orders from the last loaded date onwards
    where order_date > (select max(order_date) from {{ this }})
    {% endif %}
),

payments as (
    select
        order_id,
        payment_method,
        payment_status,
        currency,
        transaction_ref
    from {{ ref('stg_payments') }}
),

dim_customer as (
    select customer_key, customer_id
    from {{ ref('dim_customer') }}
    where is_current = true
),

dim_store as (
    select store_key, store_id
    from {{ ref('dim_store') }}
),

dim_date as (
    select date_key, full_date
    from {{ ref('dim_date') }}
),

dim_payment as (
    select payment_method_key, payment_method
    from {{ ref('dim_payment_method') }}
),

-- count of line items per order from staging
item_counts as (
    select
        order_id,
        count(*)            as item_count
    from {{ ref('stg_order_items') }}
    group by order_id
),

final as (
    select
        -- surrogate key
        {{ dbt_utils.generate_surrogate_key(['o.order_id']) }}
                                                as order_key,
        o.order_id,

        -- dimension foreign keys
        dc.customer_key,
        ds.store_key,
        dd.date_key                             as order_date_key,
        dp.payment_method_key,

        -- order attributes
        o.order_status,
        o.channel,
        o.promo_code,

        -- payment attributes
        p.payment_status,
        p.currency,
        p.transaction_ref,

        -- measures
        o.subtotal,
        o.discount_amount,
        o.shipping_cost,
        o.total_amount,
        coalesce(ic.item_count, 0)              as item_count,

        -- timestamps
        o.order_date,
        o.order_date_day

    from orders o
    left join payments p
        on o.order_id = p.order_id
    left join dim_customer dc
        on o.customer_id = dc.customer_id
    left join dim_store ds
        on o.store_id = ds.store_id
    left join dim_date dd
        on o.order_date_day = dd.full_date
    left join dim_payment dp
        on p.payment_method = dp.payment_method
    left join item_counts ic
        on o.order_id = ic.order_id
)

select * from final
