-- dim_payment_method
-- Static low-cardinality dimension built from distinct values in payments.

with payment_methods as (
    select distinct
        lower(payment_method) as payment_method
    from {{ ref('stg_payments') }}
),

categorised as (
    select
        {{ dbt_utils.generate_surrogate_key(['payment_method']) }}
                                            as payment_method_key,
        payment_method,
        case payment_method
            when 'credit_card'    then 'card'
            when 'debit_card'     then 'card'
            when 'paypal'         then 'digital_wallet'
            when 'bank_transfer'  then 'bank'
            when 'cash'           then 'cash'
            else 'other'
        end                                 as payment_category
    from payment_methods
)

select * from categorised
