-- int_order_items_enriched
-- Joins staged order items with product cost so gross_profit
-- can be calculated in fct_order_items without a redundant join there.

with order_items as (
    select * from {{ ref('stg_order_items') }}
),

products as (
    select
        product_id,
        unit_cost
    from {{ ref('stg_products') }}
),

enriched as (
    select
        oi.order_item_id,
        oi.order_id,
        oi.product_id,
        oi.quantity,
        oi.unit_price,
        oi.discount_rate,
        oi.line_total,
        p.unit_cost,
        -- gross profit = revenue minus cost of goods sold
        round(
            oi.line_total - (oi.quantity * p.unit_cost),
        2)                              as gross_profit
    from order_items oi
    left join products p
        on oi.product_id = p.product_id
)

select * from enriched
