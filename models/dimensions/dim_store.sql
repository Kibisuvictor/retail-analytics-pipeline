-- dim_store
-- Surrogate key generated from store_id.
-- Type 1 SCD — overwrites on change (no history tracking).

with stores as (
    select * from {{ ref('stg_stores') }}
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['store_id']) }}
                                        as store_key,
        store_id,
        store_name,
        store_type,
        city,
        country,
        opened_date,
        is_active
    from stores
)

select * from final
