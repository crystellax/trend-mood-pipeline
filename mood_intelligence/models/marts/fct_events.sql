{{ config(
    partition_by={'field': 'event_date', 'data_type': 'date', 'granularity': 'day'},
    cluster_by=['event_type']
) }}

with events as (

    select * from {{ ref('stg_merrec__events') }}

),

final as (

    select
        -- keys
        event_key,
        event_date,   -- joins to dim_dates
        item_id,      -- joins to dim_items
        user_id,
        session_id,

        -- what happened
        event_at,
        event_type,
        case event_type
            when 'item_view' then 1
            when 'item_like' then 2
            when 'item_add_to_cart_tap' then 3
            when 'offer_make' then 4
            when 'buy_start' then 5
            when 'buy_comp' then 6
        end as funnel_step,
        event_type = 'buy_comp' as is_purchase,

        -- measures
        case when event_type = 'buy_comp' then price_usd end as purchase_amount_usd

    from events

)

select * from final