-- Custom test: gross_profit should not be less than -10% of line_total.
-- Extreme negative profit usually signals a data quality issue.

select
    order_item_id,
    line_total,
    gross_profit,
    round(gross_profit / nullif(line_total, 0) * 100, 2) as margin_pct
from {{ ref('int_order_items_enriched') }}
where gross_profit < (line_total * -0.10)
