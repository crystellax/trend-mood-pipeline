-- M6 gold set v1: maximal top-up (enrichment sample)
-- why: only 19 maximal titles in the 300 labeled (12 in main) -> too few to score maximal in M7
-- how: same pool + same hash order as gold_set_sample_v1.sql, skip everything already drawn,
--      keep titles with a maximal-list word, take the first 40 candidates
-- NOTE: candidates are screened by keyword, so they are NOT a random sample:
--       sample_part = 'topup_maximal', no design weight, used for per-label scores only (not for weighted mixes)
-- dialect: regexp_contains / farm_fingerprint are BigQuery; standard SQL uses regexp_like / a hash like md5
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
        case
            when domain = 'handmade' then '1_handmade'
            when category_l1 = 'Vintage & collectibles' then '2_vintage_collectibles'
            when price_tier = 'luxury' then '3_luxury'
            when category_l1 = 'Men' then '4_men'
            else '5_women'
        end as stratum,
        farm_fingerprint(cast(item_id as string)) as sort_key
    from `trend-mood-pipeline.dbt_dev.dim_items`
    where domain in ('fashion', 'handmade')

),

pilot as (

    select item_id from pool order by sort_key limit 40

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
        p.*,
        row_number() over (partition by p.stratum order by p.sort_key) as draw_order
    from pool p
    where p.item_id not in (select item_id from pilot)

),

already_drawn as (

    -- the 260 main titles (incl. the 20 mini-pilot)
    select r.item_id
    from ranked r
    join allocation a using (stratum)
    where r.draw_order <= a.n_draw

),

candidates as (

    select *
    from pool
    where item_id not in (select item_id from pilot)
      and item_id not in (select item_id from already_drawn)
      -- a maximal-list word in the title (v1.1 list)
      and regexp_contains(lower(item_title), r'\b(floral|leopard|animal print|snake|croc|croco|crocodile|zebra|plaid|polka dot|camo|paisley|tie[ -]?dye|geometric|neon|hot pink|bright|metallic|glitter|sparkl|holographic|multicolou?r|sequin|beaded|rhinestone|embroider|embellish|fringe|studded|feather|boho|bohemian|platform|chunky|corset|bodycon|cut ?out|sheer|mesh|crop top|vixen|sassy|trash|whore)')
      -- skip what an earlier order would catch anyway (v1.1 orders 4 + 5)
      and not regexp_contains(lower(concat(ifnull(category_l2, ''), ' ', ifnull(category_l3, ''))), r'athletic|underwear|lingerie|\bbras?\b|bralette|wallet|eyewear|sunglasses|swim')

)

select
    'topup_maximal' as sample_part,
    stratum,
    row_number() over (order by sort_key) as draw_order,
    cast(null as float64) as design_weight,
    item_id, item_title, category_l1, category_l2, category_l3,
    brand_name, item_color, price_usd, price_tier,
    cast(null as string) as label,
    cast(null as string) as flag,
    cast(null as string) as notes,
    cast(null as string) as guide_version
from candidates
order by sort_key
limit 40
