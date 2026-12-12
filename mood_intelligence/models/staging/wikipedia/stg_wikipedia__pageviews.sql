with source as (

    select * from {{ source('raw', 'wikipedia_pageviews') }}

),

renamed as (

    select
        article as article_title,
        date as view_date,
        views as page_views,
        fetched_at

    from source

)

select * from renamed