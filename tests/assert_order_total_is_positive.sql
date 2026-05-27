-- Custom test: total_amount must be greater than zero for all orders.

select
    order_id,
    total_amount
from {{ ref('stg_orders') }}
where total_amount <= 0
