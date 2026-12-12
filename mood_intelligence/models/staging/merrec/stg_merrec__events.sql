with source as (

    select * from {{ source('raw', 'merrec_events') }}

),

renamed as (

    select
        -- unique key: no single column identifies an event, so combine the ones that do
        {{ dbt_utils.generate_surrogate_key(
            ['stime', 'user_id', 'session_id', 'event_id', 'item_id']
        ) }} as event_key,

        -- when
        stime as event_at,
        date(stime) as event_date,

        -- who did what
        user_id,
        session_id,
        event_id as event_type,
        item_id,
        product_id,

        -- item details, as entered by the seller
        name as item_title,
        price as price_usd,
        c0_name as category_l1,
        c1_name as category_l2,
        c2_name as category_l3,
        nullif(trim(brand_name), '') as brand_name,
        item_condition_name as item_condition,
        size_name as item_size,
        color as item_color,
        shipper_name,
        domain

    from source

),

deduplicated as (

    -- MerRec logs some events more than once (all exact copies); keep one per event_key
    {{ dbt_utils.deduplicate(
        relation='renamed',
        partition_by='event_key',
        order_by='event_at'
    ) }}

)

select * from deduplicated