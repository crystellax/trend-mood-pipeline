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
  