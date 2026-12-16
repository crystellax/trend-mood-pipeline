# Backlog (v2 and later)

Ideas deliberately left out of v1 to keep scope focused. Revisit once the pipeline works end to end and more MerRec files are downloaded.

## Domains
- **Hobbies:** craft supplies as a comfort-hobby signal. Handmade > Patterns, Needlecraft, Crochet, Knitting; Arts & Crafts > Paint, Drawing Supplies, Resin Art Supplies, Stamping & Embossing and other supplies. Too small in a 10-file slice (about 5,100 rows from Handmade alone).
- **Garden:** Garden & Outdoor > Live Plants (the largest), Planting Accessories, Garden Hand Tools, Watering Equipment, Garden Decor. Houseplants as a comfort behavior.
- **Big-ticket optimism signal:** Garden & Outdoor > Patio Furniture, Pool Equipment, Outdoor Power Equipment, Sauna & Hot Tub. Costly purchases that may rise when mood is positive.
- **Fitness lifestyle:** Sports & outdoors > Exercise, Yoga Equipment. Links to the spin-class / fitness threshold question.
- **Handmade non-fashion:** Handmade > Ceramics and pottery, Candles, Housewares. Dropped as off-thesis for v1.

## Signals
- **Offers (`offer_make`):** haggling as a price-sensitivity signal. Do buyers bargain harder when mood is low?
- **Time of day:** timestamps include hours; late-night browsing patterns are possible.

## Data
- **More MerRec files:** scale beyond 10 files once the pipeline works, so purchases (not just views and likes) can support weekly trends in small domains.
- **Other months:** compare May with June to October (folders 20230601 to 20231001).

## News tone (GDELT, from M5)
- **Economy-only tone:** use GKG `V2Themes` (e.g. `ECON_*`) to keep only economy articles. Closer to "how people feel about the economy", but GKG is ~22 TB and tone is a text string to split, so it needs its own cost plan.
- **US / English-only outlets:** filter `MentionSourceName` (and translation info) so the signal is closer to US mood, the market MerRec covers. Changes the signal's definition, so pick the rule before looking at results.
- **Confidence threshold:** keep only mentions with a high `Confidence` (10-100). Tests whether clearer mentions change weekly tone.
- **Rolling-median coverage rule:** compare each day to a rolling weekday median instead of the full-window median, so the March 2023 coverage break (+53% articles) doesn't make pre-break days look thin.
