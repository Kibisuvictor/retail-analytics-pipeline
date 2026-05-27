-- Custom test: every fct_orders row must resolve to a dim_date row.
-- A NULL order_date_key means the date spine is missing that date.

select
    order_id,
    order_date_day
from {{ ref('fct_orders') }}
where order_date_key is null
