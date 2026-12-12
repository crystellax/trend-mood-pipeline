with events as (

    select * from {{ ref('stg_merrec__events') }}

),

items as (

    select
        item_id,

        -- details never change within an item (checked Dec 12), so max() just picks the value
        max(product_id) as product_id,
        max(item_title) as item_title,
        max(price_usd) as price_usd,
        max(category_l1) as category_l1,
        max(category_l2) as category_l2,
        max(category_l3) as category_l3,
        max(brand_name) as brand_name,
        max(item_condition) as item_condition,
        max(item_size) as item_size,
        max(item_color) as item_color,
        max(shipper_name) as shipper_name,
        max(domain) as domain,

        min(event_at) as first_seen_at,
        max(event_at) as last_seen_at

    from events
    group by item_id

),

final as (

    select
        *,
        case
            when price_usd < 15 then 'budget'
            when price_usd < 50 then 'mid'
            when price_usd < 150 then 'premium'
            else 'luxury'
        end as price_tier

    from items

)

select * from final