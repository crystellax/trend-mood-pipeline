# Decisions
- 2026-12-08: Using MerRec (Mercari) as core demand data, because Reddit closed new API access and the Google Trends API is alpha-only.
- 2026-12-08: Project venv uses Python 3.12 (system default is 3.9, too old for current dbt).
- 2026-12-08: Created GCP project trend-mood-pipeline under my own organization; personal no-organization project quota was full.
- 2026-12-09: Added domains beyond fashion. Predictions, written before analysis:
  - Beauty (makeup, fragrance): holds steady or rises when news tone is negative (lipstick effect).
  - Travel: falls when news tone is negative (discretionary cut).
  - Arts & Crafts, Garden: rise when news tone is negative (comfort hobbies).
  - Handmade fashion: exploratory. Compare its share of fashion demand when news tone is negative vs positive.
- 2026-12-09: Narrowed handmade domain to fashion subcategories (Clothing, Accessories, Bags and purses, Jewelry). Dropped Ceramics and pottery, Candles, Housewares as off-thesis.
- 2026-12-09: Local data folders: data/raw holds untouched downloads; data/staged holds filtered files produced by ingestion scripts (v1 domains only). These feed BigQuery; dbt staging models will do the per-source cleanup there.
- 2026-12-09: The raw dataset was created before billing was linked, so it kept the sandbox's 60-day table and partition expirations, which would have deleted the May 2023 partitions on load. Added clear_sandbox_expirations() to load_to_bigquery.py so the script enforces the dataset settings on every run instead of assuming them.
## 2026-12-12: Remove duplicate MerRec events in staging
- **Found:** 2,037 event keys appeared 2+ times (4,307 rows). All were exact copies across every column: likes, add-to-cart taps, checkout starts and offers. No views or completed purchases.
- **Decision:** keep one row per key in `stg_merrec__events` with `dbt_utils.deduplicate`. Removes 2,270 rows (0.08%).
- **Why:** likely logging retries; exact copies carry no extra information. Purchase counts were unaffected.
## 2026-12-12: Price tiers in dim_items
- **Decision:** budget (<$15), mid ($15-49), premium ($50-149), luxury ($150+).
- **Why:** round numbers that roughly split resale prices; tests the lipstick effect (do cheap treats hold up when mood drops?).
- **Revisit:** after checking how many items fall in each tier.