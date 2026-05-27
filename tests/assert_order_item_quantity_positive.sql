-- Custom test: quantity must be at least 1 for every order item.

select
    order_item_id,
    order_id,
    product_id,
    quantity
from {{ ref('stg_order_items') }}
where quantity <= 0
