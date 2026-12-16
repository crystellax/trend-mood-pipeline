{{ config(
    materialized='table',
    partition_by={'field': 'mention_date', 'data_type': 'date', 'granularity': 'day'}
) }}

-- table, not a view: building this scans ~22 GiB of GDELT (the URL column),
-- so we pay once and everything downstream reads our small copy.

with source as (

    select
        MentionIdentifier,
        MentionTimeDate,
        MentionDocTone
    from {{ source('gdelt', 'eventmentions') }}
    -- COST filter only (partition pruning). the real window is applied below on mention_date.
    where _PARTITIONDATE >= date_sub(date '{{ var("news_week_start") }}', interval {{ var("partition_buffer_days") }} day)
      and _PARTITIONDATE <= date_add(date '{{ var("news_week_end") }}', interval {{ var("partition_buffer_days") }} day)
    -- 88 rows from one GDELT update (2023-01-16 06:45 UTC) had no URL and no tone
      and MentionIdentifier is not null
      and MentionDocTone is not null
),

parsed as (

    select
        MentionIdentifier as article_url,
        -- 20230515143000 (integer) -> 2023-05-15 14:30:00 (UTC)
        parse_datetime('%Y%m%d%H%M%S', cast(MentionTimeDate as string)) as seen_at,
        MentionDocTone as article_tone
    from source

),

articles as (

    -- GDELT repeats an article once per event it mentions (4.55x on avg, checked 2023-05-15).
    -- collapse to one row per article so every article gets one vote.
    select
        farm_fingerprint(article_url) as article_key,   -- 8-byte hash, cheaper to store than the URL
        min(seen_at) as first_seen_at,
        -- tone when GDELT FIRST saw the article. 12,907 URLs changed tone later (re-crawled after edits);
        -- max() would have quietly picked the most positive version.
        array_agg(article_tone order by seen_at, article_tone limit 1)[offset(0)] as article_tone,
        max(article_tone) - min(article_tone) as tone_spread,  -- should be 0; tested as a warning
        count(*) as n_mentions
    from parsed
    group by article_url

),

final as (

    select
        article_key,
        first_seen_at,
        date(first_seen_at) as mention_date,
        article_tone,
        tone_spread,
        n_mentions
    from articles
    -- the REAL window: articles first seen inside the 53 ISO weeks
    where date(first_seen_at) between date '{{ var("news_week_start") }}' and date '{{ var("news_week_end") }}'

)

select * from final