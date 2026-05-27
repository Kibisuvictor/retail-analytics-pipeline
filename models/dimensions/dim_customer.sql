-- dim_customer
-- Surrogate key generated from customer_id.
-- Type 2 SCD stubs included (valid_from / valid_to / is_current).
-- In production, use dbt snapshots to populate SCD columns.

with customers as (
    select * from {{ ref('stg_customers') }}
),

final as (
    select
        -- surrogate key
        {{ dbt_utils.generate_surrogate_key(['customer_id']) }}
                                        as customer_key,
        customer_id,
        full_name,
        first_name,
        last_name,
        email,
        is_invalid_email,
        phone,
        city,
        country,
        acquisition_channel,
        customer_segment,
        registration_date,
        date_of_birth,
        age_at_registration,
        -- SCD type 2 stubs
        registration_date::date         as valid_from,
        '9999-12-31'::date             as valid_to,
        true                            as is_current
    from customers
)

select * from final
