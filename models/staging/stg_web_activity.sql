-- stg_web_activity
-- Casts timestamp and duration, flags guest sessions.

with source as (
    select * from {{ source('raw', 'web_activity') }}
),

cleaned as (
    select
        event_id,
        session_id,
        customer_id,                                    -- NULL = guest
        lower(event_type)                               as event_type,
        event_timestamp::timestamp                      as event_timestamp,
        event_timestamp::date                           as event_date,
        product_id,                                     -- NULL = non-product page
        page_url,
        lower(device_type)                              as device_type,
        coalesce(lower(referrer_source), 'direct')      as referrer_source,
        coalesce(duration_seconds::int, 0)              as duration_seconds,
        -- flag guest sessions for easy filtering
        case when customer_id is null then true
             else false end                             as is_guest_session
    from source
)

select * from cleaned
