-- stg_order_items
-- Casts numeric columns, derives line profit placeholder (cost joined later).

with source as (
    select * from {{ source('raw', 'order_items') }}
),

cleaned as (
    select
        order_item_id,
        order_id,
        product_id,
        quantity::int                   as quantity,
        unit_price::numeric(10,2)       as unit_price,
        discount_rate::numeric(5,4)     as discount_rate,
        line_total::numeric(12,2)       as line_total
    from source
)

select * from cleaned
