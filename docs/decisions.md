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
## 2026-12-18: Gold set sampling (M6)
- **Decision:** disproportionate stratified sample with design weights. 5 strata, checked in order: handmade, vintage & collectibles, luxury tier, men, women. Draw 40 / 50 / 60 / 50 / 60 = 260, plus the 40-title pilot (dev only) = 300 labeled. Weight = stratum size / titles drawn.
- **Why:** a random 260 would give about 2 handmade and 7 vintage & collectibles titles, too few to score rare styles. A floor of 40 per stratum gives about +/-15 points. Neyman allocation was ruled out: it needs per-stratum variance I don't have, and for yes/no outcomes it collapses toward proportional.
- **Kept the full frame** (keychains, lanyards and pins included): the LLM will meet them in real data. Rule: non-wearables = none.
- **Reproducible:** order by `farm_fingerprint(cast(item_id as string))`. Query: `mood_intelligence/analyses/gold_set_sample_v1.sql`.
## 2026-12-18: Style labels v0.1 (M6)
- **Decision:** 7 labels: vintage, designer, athleisure, maximal, minimal, preloved, none. Checked in that order (first match wins). Full rules: `evals/style_guide.md`.
- **Changes from the plan's 6 labels:** added **preloved** (plain, unbranded, no-detail basics at budget/mid price), a trade-down signal. **Minimal** = plain pieces with a brand in the title or descriptive detail. **Maximal** includes bold/provocative styling (word list). **Fandom** folds into vintage only for franchises 20+ years old; current fandom = none. **Streetwear** moved to V2.
- **Inputs:** title + category + brand + price (+ color). The LLM gets the same inputs in M7 so grading is fair.
- **Why:** the 40-title pilot showed my gut labels used vintage for generic basics and leaned on price and brand, and had no home for fandom, streetwear or provocative styling.
## 2026-12-18: Style labels v0.2 (M6)
- **Designer tiers:** tier A luxury houses = designer at any price; tier B accessible luxury (Coach, Michael Kors, Tory Burch...) = designer only at $150+; fine jewelry = precious metal/stone named + $150+.
- **Minimal vs preloved:** only a brand named in the title counts for minimal; a brand only in brand_name doesn't (Amisu tank top, Express flare jeans = preloved). Colors and materials count as detail. Preloved has no price cap.
- **Also:** uniforms/workwear = none (with non-wearables and costumes); old brands without an era cue aren't vintage; maximal word list stays closed (added trash/trashy, whore/whores).
- **Why:** relabeling the 40 pilot titles with v0.1 showed where the rules were unclear (accessible luxury, cheap 'gold' jewelry, small brands, uniforms).
## 2026-12-18: Style labels v0.3 (M6)
- **Themed items → preloved:** religious, cultural/ethnic, slogans, current fandom, sports teams without an era cue, and brand icons (Playboy Bunny). A theme beats color/material detail and isn't maximal.
- **Minimal needs a well-known brand in the title;** small or unknown brands fall back to the category and the order, else preloved.
- **Kept:** franchises 20+ years old (characters, shows, films) → vintage.
- **Pilot:** 40 pilot titles finalized under v0.3 (7 labels changed from v0.1).
## 2026-12-18: Mini-pilot before freezing the guide (M6)
- **Decision:** before freezing v1.0, label 20 fresh main titles with v0.3, then fix any rule gaps. Taken from the 260 main titles: 3 handmade, 4 vintage & collectibles, 5 luxury, 4 men, 4 women (the first in each stratum's hash order). Marked `sample_part = mini_pilot` in `evals/gold_set_v1.csv`; their design weights are unchanged.
- **Why:** the rules were written from the same 40 pilot titles they were checked on (in-sample). Testing them on unseen titles finds gaps before the full labeling run, so all main titles get labeled under one frozen guide and the kappa check isn't hurt by mid-run rule changes.
- **Cost:** these 20 go to the dev set (the plan already puts ~100 titles in dev), so the test set stays untouched by rule-writing.

## 2026-12-21: Style guide v0.4 after the mini-pilot (M6)
- **Result:** 20 fresh titles labeled with v0.3; 14 of 20 matched the guide on first pass. 3 of the 6 misses were the "well-known brand" judgment (J.Crew, Keen, Vans).
- **Decisions:**
  - a tier A luxury brand on a non-wearable → `designer` (e.g. Patek Philippe novelty notebook). Tier B brands and franchises don't get the exception.
  - only the title can give an era cue; the "Vintage & collectibles" category alone doesn't make an item `vintage`.
  - duty / tactical uniform gear ("TDU") → uniforms → `none`.
  - kept the well-known brand rule for `minimal` and added examples; a brand list stays the fallback if kappa shows disagreement.
- **Why:** fix the gaps on unseen titles before freezing v1.0, so the 240 main titles are labeled under one rulebook.
- All 60 labeled rows (pilot + mini-pilot) now carry `guide_version = v0.4`; the pilot labels didn't change.

## 2026-12-21: Style guide frozen as v1.0 (M6)
- **Decision:** freeze the guide as v1.0 (same rules as v0.4) and label the 240 main titles with it.
- **Why:** the label order held up on unseen titles; the v0.4 fixes were edge cases. Changing rules mid-labeling would make labels inconsistent and lower kappa.
- **During labeling:** new edge cases get `flag = ?` + a note, not a rule change. The "well-known brand" judgment is watched in the kappa check; a closed brand list is the fallback.

## 2026-12-21: Main labels adjudicated; style guide v1.1 (M6)
- **What happened:** all 240 main titles labeled with v1.0. Checked against the guide: 175 / 240 matched. The 65 differences were reviewed one by one (`evals/gold_set_v1_main_review.csv`, `decision` column) and applied.
- **Rule changes (v1.1):**
  - **two-detail rule:** `maximal` = a maximal-list word + one more detail; `minimal` = two details, or a well-known brand in the title + one detail. A brand alone or one detail alone → `preloved`.
  - **new order 5:** underwear + lingerie, wallets, eyewear → `preloved` (unless vintage or designer first). Wallets are no longer `none`.
  - **athleisure** needs an activewear garment word, athletic shoe or activewear brand in the title; category alone isn't enough.
  - maximal list: + croc / croco / crocodile, + embellished, − ruffle (design detail).
  - **nostalgia brands** (closed list) → `vintage`: Harley-Davidson. "Genuine" was rejected as an era cue (would catch "genuine leather").
  - tier B + Selkie; activewear brands + Patagonia.
- **Knock-on:** all 300 labeled rows rechecked under v1.1 (35 more labels changed, e.g. "Black Pants" and "Eddie Bauer jacket" → `preloved`). All rows now `guide_version = v1.1`.
- **Why:** the gold set must follow the guide the LLM will be given in M7; otherwise the LLM is graded wrong for following the rules.
- **Watch:** label mix is now preloved 81 · designer 52 · none 41 · minimal 40 · vintage 35 · athleisure 32 · maximal 19 (main: maximal 12). Maximal may be too thin to score well → consider a top-up.

## 2026-12-21: Maximal top-up (enrichment sample) (M6)
- **Why:** only 19 maximal titles in the 300 randomly drawn labels (12 in main) → too few for per-label scores in M7.
- **How:** `analyses/gold_set_topup_maximal_v1.sql` takes the same pool + hash order, skips everything already drawn, keeps titles with a v1.1 maximal-list word (skipping athletic / underwear / wallet / eyewear / swim categories), first 40 candidates. Labeled with v1.1 → 31 maximal, 5 preloved, 4 vintage. Two source titles had cp437 mojibake ("WomenÆs", "AFTCOû") and were repaired.
- **Confirmed rules while labeling:** for maximal, the second detail can be any detail (a color, a fabric or a well-known brand counts); a title with a maximal-list word can't be `minimal`; bands from 2003 or earlier count as 20+ year franchises (Marilyn Manson → `vintage`).
- **Important:** the top-up is keyword-screened, **not random**: `sample_part = topup_maximal`, no design weight. Use it for per-label scores (precision / recall), **never** for weighted style-mix estimates (use the 300 random rows + design weights for those).
- **Result:** 340 labeled titles, maximal 50 (19 random + 31 top-up). All rows `guide_version = v1.1`.

