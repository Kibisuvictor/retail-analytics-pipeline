-- dim_product
-- Surrogate key generated from product_id.
-- Type 2 SCD stubs included for price / category changes.

with products as (
    select * from {{ ref('stg_products') }}
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['product_id']) }}
                                        as product_key,
        product_id,
        product_name,
        category,
        sub_category,
        brand,
        unit_cost,
        unit_price,
        gross_margin_pct,
        weight_kg,
        is_active,
        launched_date,
        -- SCD type 2 stubs
        launched_date                   as valid_from,
        '9999-12-31'::date             as valid_to,
        true                            as is_current
    from products
)

select * from final
