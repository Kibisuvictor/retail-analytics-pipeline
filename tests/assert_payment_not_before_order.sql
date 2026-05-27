-- Custom test: payment_date must not precede order_date.
-- Flags data integrity issues in the source systems.

select
    p.payment_id,
    p.order_id,
    o.order_date,
    p.payment_date
from {{ ref('stg_payments') }} p
join {{ ref('stg_orders') }}   o on p.order_id = o.order_id
where p.payment_date < o.order_date
