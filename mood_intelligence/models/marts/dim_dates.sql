with days as (

    {{ dbt_utils.date_spine(
        datepart="day",
        start_date="cast('2023-01-01' as date)",
        end_date="cast('2024-01-01' as date)"
    ) }}

),

final as (

    select
        cast(date_day as date) as date_day,
        date_trunc(cast(date_day as date), isoweek) as week_start,
        date_trunc(cast(date_day as date), month) as month_start,
        extract(year from date_day) as year,
        extract(dayofweek from date_day) in (1, 7) as is_weekend

    from days

)

select * from final