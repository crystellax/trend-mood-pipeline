-- one row per ISO week (Monday start): 53 weeks, 2022-12-26 to 2023-12-25.
-- MAIN signal = avg article tone (one vote per article). event tone = robustness check only.

with week_spine as (

    {{ dbt_utils.date_spine(
        datepart="week",
        start_date="cast('" ~ var('news_week_start') ~ "' as date)",
        end_date="date_add(cast('" ~ var('news_week_end') ~ "' as date), interval 1 day)"
    ) }}

),

day_spine as (

    {{ dbt_utils.date_spine(
        datepart="day",
        start_date="cast('" ~ var('news_week_start') ~ "' as date)",
        end_date="date_add(cast('" ~ var('news_week_end') ~ "' as date), interval 1 day)"
    ) }}

),

articles as (

    select mention_date, article_tone
    from {{ ref('stg_gdelt__articles') }}

),

events as (

    select added_date, event_tone
    from {{ ref('stg_gdelt__events') }}

),

-- ---------- coverage ----------

articles_per_day as (

    select mention_date, count(*) as n_articles
    from articles
    group by 1

),

daily_counts as (

    -- every day in the window, 0 when GDELT had nothing (e.g. 2023-03-23)
    select
        cast(d.date_day as date) as day,
        coalesce(a.n_articles, 0) as n_articles
    from day_spine d
    left join articles_per_day a on a.mention_date = cast(d.date_day as date)

),

weekday_medians as (

    -- weekends are naturally quieter, so compare each day to its own weekday
    select
        extract(dayofweek from day) as weekday_num,
        approx_quantiles(n_articles, 2)[offset(1)] as median_articles
    from daily_counts
    group by 1

),

weekly_coverage as (

    select
        date_trunc(dc.day, isoweek) as week_start,
        countif(dc.n_articles > 0) as n_days_with_news,
        min(safe_divide(dc.n_articles, m.median_articles)) as min_day_share
    from daily_counts dc
    join weekday_medians m on extract(dayofweek from dc.day) = m.weekday_num
    group by 1

),

-- ---------- signals ----------

weekly_articles as (

    select
        date_trunc(mention_date, isoweek) as week_start,
        avg(article_tone) as avg_article_tone,
        count(*) as n_articles
    from articles
    group by 1

),

weekly_events as (

    select
        date_trunc(added_date, isoweek) as week_start,
        avg(event_tone) as avg_event_tone,
        count(*) as n_events
    from events
    group by 1

),

final as (

    select
        cast(w.date_week as date) as week_start,
        date_add(cast(w.date_week as date), interval 6 day) as week_end,

        -- main signal
        wa.avg_article_tone,
        wa.n_articles,

        -- coverage (rule set before looking at tone: see source data docs)
        wc.n_days_with_news,
        wc.min_day_share,
        wc.min_day_share < {{ var('low_coverage_share') }} as is_low_coverage,

        -- robustness check only
        we.avg_event_tone,
        we.n_events

    from week_spine w
    left join weekly_articles wa on wa.week_start = cast(w.date_week as date)
    left join weekly_coverage wc on wc.week_start = cast(w.date_week as date)
    left join weekly_events we on we.week_start = cast(w.date_week as date)

)

select * from final