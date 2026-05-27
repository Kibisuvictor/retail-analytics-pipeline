-- Custom test: every active product must have unit_price > unit_cost.
-- Returns rows that FAIL the test (non-zero count = test failure).

select
    product_id,
    product_name,
    unit_cost,
    unit_price
from {{ ref('stg_products') }}
where is_active = true
  and unit_price <= unit_cost
