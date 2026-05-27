-- mart_revenue
-- Pre-aggregated daily revenue mart for BI consumption.
-- Slices: date, channel, store, product category.

with orders as (
    select * from {{ ref('fct_orders') }}
    where order_status = 'completed'
),

order_items as (
    select * from {{ ref('fct_order_items') }}
),

products as (
    select product_key, category, brand
    from {{ ref('dim_product') }}
),

dates as (
    select date_key, full_date, year, quarter, month, month_name, is_weekend
    from {{ ref('dim_date') }}
),

stores as (
    select store_key, store_name, store_type, country
    from {{ ref('dim_store') }}
),

joined as (
    select
        d.full_date,
        d.year,
        d.quarter,
        d.month,
        d.month_name,
        d.is_weekend,
        o.channel,
        s.store_name,
        s.store_type,
        s.country                   as store_country,
        p.category                  as product_category,
        p.brand,

        -- revenue metrics
        count(distinct o.order_key) as order_count,
        sum(oi.line_total)          as total_revenue,
        sum(oi.gross_profit)        as total_gross_profit,
        sum(oi.quantity)            as units_sold,
        avg(o.total_amount)         as avg_order_value,
        round(
            sum(oi.gross_profit) /
            nullif(sum(oi.line_total), 0) * 100
        , 2)                        as gross_margin_pct

    from orders o
    inner join order_items oi   on o.order_key  = oi.order_key
    left join  products p       on oi.product_key = p.product_key
    left join  dates d          on o.order_date_key = d.date_key
    left join  stores s         on o.store_key   = s.store_key

    group by 1,2,3,4,5,6,7,8,9,10,11,12
)

select * from joined
