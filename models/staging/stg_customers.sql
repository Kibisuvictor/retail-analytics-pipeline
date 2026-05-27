-- stg_customers
-- Casts types, renames for consistency, derives age, flags invalid emails.

with source as (
    select * from {{ source('raw', 'customers') }}
),

cleaned as (
    select
        customer_id,
        trim(first_name)                                        as first_name,
        trim(last_name)                                         as last_name,
        trim(first_name) || ' ' || trim(last_name)             as full_name,
        lower(trim(email))                                      as email,
        -- flag invalid emails (missing @ symbol)
        case
            when lower(trim(email)) ~ '^[^@]+@[^@]+\.[^@]+$'
            then false
            else true
        end                                                     as is_invalid_email,
        phone,
        city,
        upper(country)                                          as country,
        lower(acquisition_channel)                              as acquisition_channel,
        lower(customer_segment)                                 as customer_segment,
        registration_date::timestamp                            as registration_date,
        date_of_birth::date                                     as date_of_birth,
        -- derived age at registration
        date_part(
            'year',
            age(registration_date::timestamp, date_of_birth::date)
        )::int                                                  as age_at_registration
    from source
)

select * from cleaned
