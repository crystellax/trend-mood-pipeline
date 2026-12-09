"""Follow-up checks on the MerRec slice: timestamps, hidden clothing, repeated items."""

import duckdb

con = duckdb.connect()
con.sql("CREATE VIEW events AS SELECT * FROM read_parquet('data/raw/merrec/**/*.parquet')")

print("1. Do timestamps include a time of day?")
print(con.sql("""
    SELECT count(DISTINCT hour(stime)) AS distinct_hours,
           count(DISTINCT CAST(stime AS DATE)) AS distinct_days
    FROM events
"""))

print("2a. Subcategories inside Vintage & collectibles:") 
# see Jewelry, Bags and purses, Clothing
# see Exercise, Apparel, Cycling EQuipment, Yoga Equipment, Fan shop(?), Other (?), Footwear(?)
print(con.sql("""
    SELECT c0_name, c1_name, count(*) AS n
    FROM events
    WHERE c0_name IN ('Vintage & collectibles', 'Sports & outdoors', 'Beauty')
    GROUP BY 1, 2
    ORDER BY 1, 3 DESC
"""))

print("3. How often does the same item appear?")
print(con.sql("""
    SELECT count(*) AS rows,
           count(DISTINCT item_id) AS distinct_items,
           round(count(*) / count(DISTINCT item_id), 1) AS rows_per_item
    FROM events
"""))

print("4. Subcategories inside Other, Handmade, Arts & Crafts, Garden & Outdoor:")
con.sql("""
    SELECT c0_name, c1_name, count(*) AS n
    FROM events
    WHERE c0_name IN ('Other', 'Handmade', 'Arts & Crafts', 'Garden & Outdoor')
    GROUP BY 1, 2
    ORDER BY 1, 3 DESC
""").show(max_rows=200)