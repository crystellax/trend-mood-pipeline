-- every ISO week in dim_dates must have a news-tone row.
-- returns the missing weeks; the test fails if it returns anything.
select distinct week_start from {{ ref('dim_dates') }}
except distinct
select week_start from {{ ref('fct_news_tone_weekly') }}