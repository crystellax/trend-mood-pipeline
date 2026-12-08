"""Profile the downloaded MerRec shards, then keep only fashion rows in a smaller file."""

from pathlib import Path

import duckdb

RAW_GLOB = "data/raw/merrec/**/*.parquet"
OUT_DIR = Path("data/staged")
OUT_FILE = OUT_DIR / "merrec_fashion_sample.parquet"

# Fill these in after reading the profile output below.
FASHION_TOP_CATEGORIES = ["Women", "Men"]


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
    categories = ", ".join(f"'{c}'" for c in FASHION_TOP_CATEGORIES)
    con.sql(
        f"""
        COPY (
            SELECT stime, user_id, session_id, event_id, item_id, product_id, name, price,
                   c0_name, c1_name, c2_name, brand_name, item_condition_name,
                   size_name, color, shipper_name
            FROM events
            WHERE c0_name IN ({categories})
        ) TO '{OUT_FILE}' (FORMAT PARQUET)
        """
    )
    print(con.sql(f"SELECT count(*) AS fashion_rows FROM read_parquet('{OUT_FILE}')"))


if __name__ == "__main__":
    main()
