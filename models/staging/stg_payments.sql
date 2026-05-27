-- stg_payments
-- Casts timestamps and amounts, standardises method and status values.

with source as (
    select * from {{ source('raw', 'payments') }}
),

cleaned as (
    select
        payment_id,
        order_id,
        payment_date::timestamp         as payment_date,
        lower(payment_method)           as payment_method,
        amount::numeric(12,2)           as amount,
        upper(currency)                 as currency,
        lower(payment_status)           as payment_status,
        transaction_ref
    from source
)

select * from cleaned
