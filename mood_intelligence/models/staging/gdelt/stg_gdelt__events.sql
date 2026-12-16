{{ config(
    materialized='table',
    partition_by={'field': 'added_date', 'data_type': 'date', 'granularity': 'day'}
) }}

-- ROBUSTNESS signal only. AvgTone = avg tone of the articles in the 15-min update
-- where the event was first seen; frozen after that (see source data docs).

with source as (

    select
        GLOBALEVENTID,
        DATEADDED,
        AvgTone
    from {{ source('gdelt', 'events') }}
    -- COST filter only; the real window is applied on added_date below
    where _PARTITIONDATE >= date_sub(date '{{ var("news_week_start") }}', interval {{ var("partition_buffer_days") }} day)
      and _PARTITIONDATE <= date_add(date '{{ var("news_week_end") }}', interval {{ var("partition_buffer_days") }} day)
      and GLOBALEVENTID is not null
      and AvgTone is not null

),

parsed as (

    select
        GLOBALEVENTID as event_id,
        -- DATEADDED = when GDELT logged the event (UTC), NOT SQLDATE (when it happened)
        parse_datetime('%Y%m%d%H%M%S', cast(DATEADDED as string)) as added_at,
        AvgTone as event_tone
    from source

)

select
    event_id,
    added_at,
    date(added_at) as added_date,
    event_tone
from parsed
where date(added_at) between date '{{ var("news_week_start") }}' and date '{{ var("news_week_end") }}'