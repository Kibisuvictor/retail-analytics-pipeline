-- stg_stores
-- Minimal casting — store data is clean.

with source as (
    select * from {{ source('raw', 'stores') }}
),

cleaned as (
    select
        store_id,
        trim(store_name)        as store_name,
        lower(store_type)       as store_type,
        trim(city)              as city,
        upper(country)          as country,
        opened_date::date       as opened_date,
        is_active::boolean      as is_active
    from source
)

select * from cleaned
