-- dim_date
-- Calendar spine pre-generated for 2022-01-01 through 2025-12-31.
-- Uses dbt_utils.date_spine macro.

with date_spine as (
    {{
        dbt_utils.date_spine(
            datepart   = "day",
            start_date = "cast('2022-01-01' as date)",
            end_date   = "cast('2026-01-01' as date)"
        )
    }}
),

calendar as (
    select
        cast(to_char(date_day, 'YYYYMMDD') as int)  as date_key,
        date_day                                     as full_date,
        extract(year    from date_day)::int          as year,
        extract(quarter from date_day)::int          as quarter,
        extract(month   from date_day)::int          as month,
        to_char(date_day, 'Month')                   as month_name,
        to_char(date_day, 'Mon')                     as month_short,
        extract(week    from date_day)::int          as week_of_year,
        extract(dow     from date_day)::int          as day_of_week,
        to_char(date_day, 'Day')                     as day_name,
        to_char(date_day, 'Dy')                      as day_short,
        case when extract(dow from date_day) in (0,6)
             then true else false end                as is_weekend,
        -- placeholder — extend with a public holiday seed file
        false                                        as is_holiday
    from date_spine
)

select * from calendar
