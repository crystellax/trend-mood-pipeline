-- one-day peek: does partition date match publish date? what does tone look like?
select
    _PARTITIONDATE as partition_date, -- BQ only
    -- non BQ:
    -- CAST(SUBSTRING(s,1,4) || '-' || SUBSTRING(s,5,2) || '-' || SUBSTRING(s,7,2) AS DATE)
    parse_date('%Y%m%d', substr(cast(MentionTimeDate as string), 1, 8)) as mention_date,
    count(*) as n_mentions,
    round(avg(MentionDocTone), 3) as avg_tone,
    round(min(MentionDocTone), 2) as min_tone,
    round(max(MentionDocTone), 2) as max_tone
from `gdelt-bq.gdeltv2.eventmentions_partitioned`
where _PARTITIONDATE = date '2023-05-15'
group by 1, 2
order by 2