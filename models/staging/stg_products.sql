-- stg_products
-- Casts numeric and boolean columns, derives gross margin.

with source as (
    select * from {{ source('raw', 'products') }}
),

cleaned as (
    select
        product_id,
        trim(product_name)                                      as product_name,
        trim(category)                                          as category,
        trim(sub_category)                                      as sub_category,
        trim(brand)                                             as brand,
        unit_cost::numeric(10,2)                                as unit_cost,
        unit_price::numeric(10,2)                               as unit_price,
        -- derived: gross margin percentage
        round(
            (unit_price::numeric - unit_cost::numeric)
            / nullif(unit_price::numeric, 0) * 100, 2
        )                                                       as gross_margin_pct,
        weight_kg::numeric(6,2)                                 as weight_kg,
        is_active::boolean                                      as is_active,
        launched_date::date                                     as launched_date
    from source
)

select * from cleaned
