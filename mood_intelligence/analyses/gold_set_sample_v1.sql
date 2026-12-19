-- M6 gold set v1: 40 pilot titles (dev only) + 260 stratified titles with design weights
-- strata are checked in order; each listing lands in exactly one
with pool as (

    select
        item_id,
        item_title,
        category_l1,
        category_l2,
        category_l3,
        brand_name,
        item_color,
        round(price_usd, 2) as price_usd,
        price_tier,
        domain,
        case
            when domain = 'handmade' then '1_handmade'
            when category_l1 = 'Vintage & collectibles' then '2_vintage_collectibles'
            when price_tier = 'luxury' then '3_luxury'
            when category_l1 = 'Men' then '4_men'
            else '5_women'
        end as stratum,
        farm_fingerprint(cast(item_id as string)) as sort_key   -- repeatable "random" order
    from `trend-mood-pipeline.dbt_dev.dim_items`
    where domain in ('fashion', 'handmade')

),

pilot as (

    -- the same 40 titles i already read (first 40 in hash order)
    select * from pool
    order by sort_key
    limit 40

),

eligible as (

    -- everything except the pilot, so no title lands in both dev and test
    select * from pool
    where item_id not in (select item_id from pilot)

),

allocation as (

    select '1_handmade' as stratum, 40 as n_draw union all
    select '2_vintage_collectibles', 50 union all
    select '3_luxury', 60 union all
    select '4_men', 50 union all
    select '5_women', 60

),

ranked as (

    select
        e.*,
        row_number() over (partition by e.stratum order by e.sort_key) as draw_order,
        count(*) over (partition by e.stratum) as stratum_size
    from eligible e

),

main as (

    select
        r.*,
        r.stratum_size / a.n_draw as design_weight   -- listings each sampled title stands for
    from ranked r
    join allocation a using (stratum)
    where r.draw_order <= a.n_draw

),

combined as (

    select
        'pilot' as sample_part,
        stratum,
        row_number() over (order by sort_key) as draw_order,
        cast(null as float64) as design_weight,
        item_id, item_title, category_l1, category_l2, category_l3,
        brand_name, item_color, price_usd, price_tier
    from pilot

    union all

    select
        'main' as sample_part,
        stratum,
        draw_order,
        design_weight,
        item_id, item_title, category_l1, category_l2, category_l3,
        brand_name, item_color, price_usd, price_tier
    from main

)

select
    *,
    cast(null as string) as label,           -- minimal / maximal / vintage / athleisure / designer / none
    cast(null as string) as flag,            -- "?" if unsure
    cast(null as string) as notes,
    cast(null as string) as guide_version    -- e.g. v0.1
from combined
order by sample_part desc, stratum, draw_order   -- pilot first