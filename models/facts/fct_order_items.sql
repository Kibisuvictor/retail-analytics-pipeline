-- fct_order_items
-- Grain: one row per product line within an order.
-- Incremental on order_date (resolved via join to fct_orders).
-- Contains all product-level revenue and margin metrics.

{{
    config(
        materialized        = 'incremental',
        unique_key          = 'order_item_key',
        incremental_strategy= 'delete+insert'
    )
}}

with order_items as (
    select * from {{ ref('int_order_items_enriched') }}
),

orders as (
    select
        order_key,
        order_id,
        customer_key,
        order_date_key,
        order_date_day
    from {{ ref('fct_orders') }}

    {% if is_incremental() %}
    where order_date > (select max(o.order_date)
                        from {{ this }} oi
                        join {{ ref('fct_orders') }} o on oi.order_key = o.order_key)
    {% endif %}
),

dim_product as (
    select product_key, product_id
    from {{ ref('dim_product') }}
    where is_current = true
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['oi.order_item_id']) }}
                                                as order_item_key,
        oi.order_item_id,

        -- foreign keys
        o.order_key,
        dp.product_key,
        o.customer_key,
        o.order_date_key,

        -- measures
        oi.quantity,
        oi.unit_price,
        oi.unit_cost,
        oi.discount_rate,
        oi.line_total,
        oi.gross_profit

    from order_items oi
    inner join orders o
        on oi.order_id = o.order_id
    left join dim_product dp
        on oi.product_id = dp.product_id
)

select * from final
