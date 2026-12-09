"""Profile the downloaded MerRec shards, then keep only fashion rows in a smaller file."""

from pathlib import Path

import duckdb

RAW_GLOB = "data/raw/merrec/**/*.parquet"
OUT_DIR = Path("data/staged")
OUT_FILE = OUT_DIR / "merrec_fashion_sample.parquet"

#Filters
#Top-level categories to keep + domain each belongs to
KEEP_TOP = {"Women": "fashion", "Men": "fashion", "Beauty": "beauty"}

#Useful subcategories to keep from other top-level categories
KEEP_SUB = {
    # Fashion hidden in other categories
    ("Vintage & collectibles", "Clothing"): "fashion",
    ("Vintage & collectibles", "Bags and purses"): "fashion",
    ("Vintage & collectibles", "Accessories"): "fashion",
    ("Vintage & collectibles", "Jewelry"): "fashion",
    ("Sports & outdoors", "Apparel"): "fashion",
    ("Sports & outdoors", "Footwear"): "fashion",
    # Travel: discretionary spending, expected to fall when mood drops
    ("Other", "Daily & travel items"): "travel",
    ("Other", "Travel & Luggage"): "travel",
    # Handmade fashion: compared against mass-market fashion
    ("Handmade", "Clothing"): "handmade",
    ("Handmade", "Accessories"): "handmade",
    ("Handmade", "Bags and purses"): "handmade",
    ("Handmade", "Jewelry"): "handmade",
}

def main() -> None:
    con = duckdb.connect()
    con.sql(f"CREATE VIEW events AS SELECT * FROM read_parquet('{RAW_GLOB}')")

    print("Columns and types:")
    print(con.sql("DESCRIBE events"))

    print("Rows and date range:")
    print(con.sql("SELECT count(*) AS rows, min(stime) AS first, max(stime) AS last FROM events"))

    print("Event types:")
    print(con.sql("SELECT event_id, count(*) AS n FROM events GROUP BY 1 ORDER BY 2 DESC"))

    print("Top-level categories:")
    print(con.sql("SELECT c0_name, count(*) AS n FROM events GROUP BY 1 ORDER BY 2 DESC"))

    print("Missing brand share:")
    print(con.sql("SELECT avg(CASE WHEN brand_name IS NULL OR brand_name = '' THEN 1 ELSE 0 END) AS share FROM events"))

    OUT_DIR.mkdir(parents=True, exist_ok=True)
    
    top_cases = " ".join(f"WHEN c0_name = '{c}' THEN '{d}'" for c, d in KEEP_TOP.items())
    sub_cases = " ".join(
        f"WHEN c0_name = '{c0}' AND c1_name = '{c1}' THEN '{d}'"
        for (c0, c1), d in KEEP_SUB.items()
    )
    con.sql(
        f"""
        COPY (
            SELECT *
            FROM (
                SELECT stime, user_id, session_id, event_id, item_id, product_id, name, price,
                       c0_name, c1_name, c2_name, brand_name, item_condition_name,
                       size_name, color, shipper_name,
                       CASE {top_cases} {sub_cases} END AS domain
                FROM events
            )
            WHERE domain IS NOT NULL
        ) TO '{OUT_FILE}' (FORMAT PARQUET)
        """
    )
    print(con.sql(f"""
        SELECT domain, count(*) AS rows
        FROM read_parquet('{OUT_FILE}')
        GROUP BY 1 ORDER BY 2 DESC
    """))


if __name__ == "__main__":
    main()
