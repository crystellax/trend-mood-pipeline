# Style guide: listing style labels

**Version:** v1.1 (frozen, Dec 21, 2026). Written after adjudicating the 240 main labels; all 300 labeled titles follow it. Don't change the rules while labeling: flag `?` and add a note instead; fixes go into a later version.
**Used for:** the hand-labeled gold set (`evals/gold_set_v1.csv`, M6) and the LLM style labeler (M7).
**Data:** MerRec listings (Mercari US, 2023), fashion + handmade domains. Real data.

## 1. The task

Give each listing **exactly one** style label from the 7 below.

**Inputs you may use** (the LLM gets the same inputs in M7, so grading is fair):
- `item_title` (the main evidence)
- `category_l1`, `category_l2`, `category_l3`
- `brand_name` (used **only** for the designer check)
- `price_usd` / `price_tier` (budget < $15, mid $15-49, premium $50-149, luxury $150+)
- `item_color` (often empty)

**Don't use** anything outside these fields: photos, outside searches, or what you know about the seller.

## 2. How to decide: check the labels in this order

Go down the list and stop at the **first** label that fits. This order is also the tie-breaker when two labels fit.

| order | label | one-line test |
| --- | --- | --- |
| 1 | `none` (not a style item) | is it something you don't wear, a uniform, or a costume? (tier A luxury brand on a non-wearable → `designer`) |
| 2 | `vintage` | is there an era cue, a 20+ year old franchise, or a nostalgia brand? |
| 3 | `designer` | tier A brand (any price), tier B brand at $150+, or fine jewelry at $150+? |
| 4 | `athleisure` | is there an activewear garment word, an athletic shoe, or an activewear brand in the title? |
| 5 | `preloved` (category) | is it underwear / lingerie, a wallet, or eyewear? |
| 6 | `maximal` | is there a maximal-list word **plus one more detail**? |
| 7 | `preloved` (themed) | is the main signal a theme (religious, cultural, slogan, current fandom, sports, brand icon)? |
| 8 | `minimal` | **two details**, or a **well-known brand in the title + one detail**? |
| 9 | `preloved` | anything plainer: one detail only, a brand only, or nothing (any price) |
| 10 | `none` | nothing above fits |

**Counting details (v1.1):** a *detail* is a maximal-list word, a color, a fabric or material (incl. jewelry metals and stones), or a specific design detail. A **well-known brand in the title** also counts as one. Garment types, cuts ("high rise", "slim fit"), sizes and condition don't count.

Examples of the order at work: "Vintage Gucci bag" → `vintage` (2 comes before 3). "Louis Vuitton leopard scarf" → `designer` (3 before 6). "Lululemon leopard leggings" → `athleisure` (4 before 6).

## 3. The labels

### `none` (order 1): not a style item
Always `none`, checked first:
- **non-wearables:** keychains, lanyards, badge reels, pins, patches, charms, ID holders, car accessories, home items, kits, figures, plush
  - **exception (v0.4):** a **tier A** luxury brand on a non-wearable skips to `designer` ("Patek Philippe novelty notebook" → `designer`). Tier B brands and franchises don't get this exception ("Hello Kitty car plate" → `none`).
- **uniforms and workwear:** scrubs, chef coats, work uniforms, school uniforms, duty / tactical uniform gear ("TDU" = Tactical Duty Uniform)
- **costumes and cosplay**

Bags, jewelry, watches, hats and shoes **are** wearable, so check them against the labels. Wallets and eyewear aren't `none` either: see order 5 (v1.1).

### `vintage` (order 2): an earlier era, or nostalgia
**Definition:** the listing points to a **past era** (20+ years before 2023, so 2003 or earlier), or to a **franchise that's 20+ years old** (nostalgia). Seller-stated: we can't check real age, so the seller's era words count.

**Only the title counts** (v0.4): the category "Vintage & collectibles" alone is **not** an era cue. No era word in the title → keep checking.

**Counts as an era cue:**
- a decade or year from 2003 or earlier: "40s-60s", "1950s", "90s", "1993"
- the words "vintage", "retro" (as a style), "Y2K", "antique", "throwback", "deadstock"
- "vintage-style" / "vintage but new" (a retro style counts)

**Counts as nostalgia fandom (franchise first appeared in 2003 or earlier):**
- characters, films, shows, games, bands: Star Wars, classic Disney characters, Looney Tunes, Hello Kitty / Sanrio, Peanuts
- **sports teams only with an era cue**: "Cooperstown", "throwback", a past year, a retired player on a throwback brand (Mitchell & Ness)

**Nostalgia brands (closed list, v1.1)** → `vintage` even without an era word: Harley-Davidson. Add brands with the date.

**Not vintage:**
- sneaker model names: "Air Jordan **Retro** 1", "2012 Retro Jordan 11" (Nike product line; a year after 2003) → check the next labels
- a year after 2003: "2006 festival shirt", "2012 graduate tee"
- **current fandom** (franchise after 2003): Taylor Swift Eras Tour, BTS, ATEEZ, Demon Slayer → themed → `preloved`
- current sports merch with no era cue → themed → `preloved`
- **brand icons and mascots** (the Playboy Bunny): a brand's logo isn't a character franchise → themed → `preloved`
- **old product brands without an era cue** (Fossil, Levi's, Coach): a brand's age isn't nostalgia → keep checking (only the nostalgia-brand list above counts)
- "rare", "brand new", "OOAK", "genuine" aren't era cues

**Examples** (made up, not from the gold set):
- "70s Suede Fringe Jacket" → `vintage`
- "Vintage Mickey Mouse Sweatshirt" → `vintage`
- "Y2K Butterfly Clip Set" → `vintage`
- "Jordan 11 Retro Concord" → not vintage (→ `athleisure`)

### `designer` (order 3): luxury brands and fine jewelry
**Three ways in.** Check the brand in the title **and** `brand_name`; if they disagree, **the title wins**.

**Tier A · luxury houses → `designer` at any price**
- **fashion houses:** Louis Vuitton, Gucci, Chanel, Hermès, Prada, Miu Miu, Dior, Saint Laurent / YSL, Balenciaga, Bottega Veneta, Fendi, Givenchy, Valentino (Garavani), Versace, Burberry, Alexander McQueen, Celine, Loewe, Christian Louboutin, Golden Goose, MCM
- **jewelry + watch houses:** Tiffany & Co., Cartier, David Yurman, Van Cleef & Arpels, Rolex, Patek Philippe, Omega, Chrome Hearts
- **luxury streetwear + designer collabs:** Off-White (incl. "Nike x Off-White"), Supreme, A Bathing Ape / Bape, Gallery Dept, Comme des Garçons, Acne Studios

**Tier B · accessible luxury → `designer` only at the luxury price tier ($150+)**; under $150, keep checking (`minimal` if the title also has a detail, else `preloved`)
- Coach, Michael Kors, Kate Spade, Tory Burch, Marc Jacobs, Dooney & Bourke, Brahmin, Longchamp, Furla, Rebecca Minkoff, Stuart Weitzman, Kurt Geiger, Ted Baker, Hugo Boss, Mulberry, Vince, Theory, Rag & Bone, Alice + Olivia, Sandro, Maje, Selkie (v1.1)

**Fine jewelry · tier 1 → `designer`** when **both**:
- a **precious metal or stone** is named in the title or any category column: solid gold (10k, 14k, 18k, 22k, 24k), platinum, diamond, sapphire, ruby, emerald
- **and** the price tier is **luxury ($150+)**

**Fine jewelry · tier 2 → keep checking** (`minimal` with two materials or brand + material, else `preloved`): any jewelry under $150, or with semi-precious materials only: sterling silver / S925, gold-plated, gold-tone, gold-filled, quartz, topaz, amethyst, turquoise, crystal, cubic zirconia (CZ)

**Rules:**
- **price alone never makes a designer item.** A $285 sneaker isn't designer; a $90 Off-White tee is.
- watch for look-alike names: **Mario Valentino ≠ Valentino**.
- a **tier A** brand on a non-wearable is still `designer` ("Patek Philippe novelty notebook" → `designer`, v0.4). Look-alikes and "-inspired" items aren't the brand ("Gucci-inspired" ≠ Gucci).
- add new brands to tier A or B with the date (check them against The RealReal's designer directory).

### `athleisure` (order 4): activewear and athletic shoes
**Definition:** clothing made for exercise or sport that's also worn casually, plus **athletic sneakers**.

**Signals:**
- garments: leggings, sports bra, joggers, sweatpants, athletic shorts, athletic skort, track jacket, tech tee
- activewear brands: Lululemon, Athleta, Aybl, Zella, Vuori, Gymshark, Alo, Patagonia (v1.1)
- athletic shoes: running, basketball, training sneakers (Nike, Adidas, New Balance, Jordan, Skechers athletic)
- **the title decides (v1.1):** it needs an activewear garment word, an athletic shoe word, or an activewear / athletic brand **in the title**. The category alone ("Athletic apparel", "Shoes > Athletic") isn't enough: "Medium Shorts and Tanks Sets" or "men shoes" → keep checking

**Not athleisure:**
- technical outdoor gear (hiking or fishing sandals, tactical belts) → keep checking (usually `minimal` with two details or brand + detail; tactical **uniform** gear → `none`)
- swimwear → keep checking
- fashion sneakers (category "Fashion sneakers", e.g. platform Converse) → keep checking

### `preloved` · category (order 5): underwear, wallets, eyewear (v1.1)
These go to `preloved` whatever their color or style words, unless order 2 (vintage) or 3 (designer, e.g. a tier A wallet) caught them first:
- **underwear + lingerie:** bras, bralettes, boxers, briefs, panties, lingerie sets, babydolls (a corset bra too). Sports bras are activewear → order 4. Swimwear isn't underwear.
- **wallets:** wallets, coin purses, card holders
- **eyewear:** glasses, eyeglass frames, sunglasses

### `maximal` (order 6): bold looks and bold styling
**Definition:** the listing uses a word from the list below **plus at least one more detail** (another listed word, a color, a material, a design detail, or a well-known brand in the title). **One listed word alone → `preloved`** (v1.1). **The list is closed**: only listed words count (an open list is a V2 idea). Match ignoring capital letters and plural / -y forms.

- **prints:** floral, leopard, animal print, snake, croc / croco / crocodile, zebra, plaid, polka dot, camo, paisley, tie-dye, geometric
- **color:** neon, hot pink, bright, metallic, glitter, sparkly, holographic, multicolor
- **embellishment:** sequin, beaded, rhinestone, embroidered, embellished, fringe, studded, feather ("ruffle" was removed in v1.1: it's a design detail)
- **silhouette / style:** boho / bohemian, platform, chunky
- **bold / provocative styling:** corset, bodycon, cutout, sheer, mesh, lingerie-style, crop top, vixen, sassy, trash / trashy, whore / whores

**Not maximal:**
- one listed word alone: "Leopard Print Blouse", "Polka Dot Pajama Set" → `preloved` (v1.1)
- one colored basic: "teal tank", "green sweater" → `preloved` (one detail isn't enough for minimal either)
- "lace-up" (a closure) is not lace fabric
- graphic tees with no listed word → keep checking (usually `preloved`)

### `preloved` · themed (order 7): theme beats detail
**Definition:** the title's **main signal is a theme or identity**, not plainness or boldness. A color or material in the title **doesn't** make it minimal. Themed items are **not** maximal either (a theme isn't a bold look).

**Themes:**
- **religious:** "Jesus Loves You hoodie", cross necklace
- **cultural / ethnic:** "Indian bangles", "Mexican embroidered"... (a maximal word + another detail still wins at order 6)
- **slogan / message:** "Mama", "Good Vibes Only"
- **current fandom** (after 2003): Taylor Swift, BTS, Demon Slayer
- **sports teams** with no era cue
- **brand icons / mascots:** the Playboy Bunny

**Examples** (made up):
- "Maroon Jesus Saves Hoodie" → `preloved` (theme beats the color)
- "Playboy Bunny Logo Tee" → `preloved`
- "Vintage Mickey Mouse Sweatshirt" → `vintage` (order 2 comes first)

### `minimal` (order 8): two details, or a well-known brand + a detail
**Definition (v1.1):** a **plain** piece (no maximal word, no theme) with **two details**, or a **well-known brand in the title plus one detail**. A brand alone or one detail alone → `preloved`. The two kinds of signal:
- a **well-known brand named in the title**: a widely sold national or global brand ("Zara high rise jeans", "Anthropologie sweater", "Levi's", "Jessica Simpson sandals"; from the mini-pilot: J.Crew, Keen, Vans, Eddie Bauer, Urban Outfitters). Outdoor and skate brands count too. A brand that's only in `brand_name` **doesn't count**. **Small or unknown brands** ("UpWest", "Andree by Unit", "Pura Vida") **don't count either**: use the category for context and keep checking; if nothing else fits → `preloved`.
- **descriptive detail**: a color, a fabric or material (including jewelry metals and stones), or a specific design detail (incl. ruffle, peplum, moc toe, high neck)

**Counts as descriptive detail:** ivory, black, navy, maroon, pink, cashmere, wool, linen, silk, 100% cotton, leather, gold, silver, S925, diamond, rose quartz, ribbed, mock neck, V-neck, cable knit, acid wash

**Doesn't count as detail:** garment-type words alone (tank top, jeans, flare jeans, tunic, blouse, hoodie), sizes, condition ("NWT", "EUC", "new")

**Examples** (made up):
- "Ivory 100% Cashmere Long Sleeve Sweater" → `minimal` (color + fabric)
- "Madewell Black High Rise Jeans" → `minimal` (brand + color) · "Madewell High Rise Jeans" → `preloved` (brand only; a cut isn't detail)
- "Black Ribbed Tank" → `minimal` (color + knit)
- "Coach Leather Crossbody, $95" → `minimal` (tier B under $150 → brand + leather)
- "Black Pants", "Flowy blue top", "Eddie Bauer jacket" → `preloved` (one detail, or brand only)

### `preloved` (order 9): plain, generic basics
**Definition (v1.1):** a piece without enough detail for maximal or minimal: **nothing, one detail only, or a brand only**, at **any price**. Think "thrift-rack basics". A brand in `brand_name` alone doesn't change this. (On resale sites "preloved" usually just means *secondhand*; here it means **generic basics only**. Every listing in the data is secondhand.)

**Examples** (made up):
- "Tank Top" (brand_name: some brand) → `preloved`
- "Flare jeans" → `preloved` (a cut word is a garment type, not detail)
- "Zip up hoodie, $55" → `preloved` (no price cap)
- "Graphic tee" → `preloved`
- "UpWest Bikini Bottoms" → `preloved` (small brand, no detail)

### `none` (order 10): no clear style signal
Nothing above fits. With preloved having no price cap, this should be rare for clothing.

## 4. Flags and notes

- **`flag` = `?`** whenever you hesitate. Flagged titles become new rules or examples.
- **`notes`**: a few words on why, especially for flagged titles and ties. Name the rule you used ("order 3 beat 5").
- **`guide_version`**: the version you labeled with (`pilot`, `v0.1`, `v0.2`, `v0.3`, `v0.4`, `v1.0`, `v1.1`).

## 5. Open questions

- [x] ~~Small or unknown brands in the title~~ → don't count; check the category, keep going down the order, else `preloved` (v0.3)
- [ ] "Well-known brand" is a judgment call: watch it in the relabel + kappa check. If it causes disagreement, replace it with a brand list. (mini-pilot: 3 of 6 disagreements were this; kept the rule, added examples, v0.4)
- [x] ~~Does the category "Vintage & collectibles" count as an era cue?~~ → no, only the title (v0.4)
- [x] ~~Tier A brand on a non-wearable?~~ → `designer` (v0.4)
- [x] ~~Tactical duty gear?~~ → uniform → `none` (v0.4)

## Changelog

- **v1.1 · 2026-12-21:** after adjudicating the 240 main labels against v1.0 (175 / 240 matched; 65 reviewed one by one).
  - **two-detail rule:** `maximal` needs a listed word + one more detail; `minimal` needs two details, or a well-known brand + one detail. Anything plainer → `preloved`.
  - **new order 5:** underwear + lingerie, wallets, eyewear → `preloved` (wallets no longer `none`).
  - **athleisure needs a signal in the title**; the category alone isn't enough.
  - maximal list: **+ croc / croco / crocodile, + embellished, − ruffle** (now a design detail).
  - **nostalgia brands** list → `vintage`: Harley-Davidson. "Genuine" is not an era cue.
  - tier B **+ Selkie**; activewear brands **+ Patagonia**.
  - all 300 labeled titles rechecked and set to `v1.1`.

- **v1.0 · 2026-12-21:** frozen (same rules as v0.4) for labeling the 240 main titles.

- **v0.4 · 2026-12-21:** after the mini-pilot (20 fresh titles labeled with v0.3; 14 of 20 matched the guide).
  - **tier A brands beat "non-wearable"**: a tier A luxury brand on a non-wearable → `designer`.
  - **only the title gives an era cue**: the "Vintage & collectibles" category alone doesn't make an item `vintage`.
  - **duty / tactical uniform gear** ("TDU") → uniforms → `none`.
  - kept the well-known brand rule for minimal; added J.Crew, Keen, Vans, Eddie Bauer, Urban Outfitters as examples (outdoor and skate brands count).

- **v0.3 · 2026-12-18:** after reviewing the pilot with v0.2.
  - new order 6: **themed items → `preloved`** (religious, cultural/ethnic, slogan, current fandom, sports teams w/o era cue, brand icons like the Playboy Bunny). A theme beats color/material detail, and a theme isn't maximal.
  - **minimal needs a well-known brand** in the title; small or unknown brands → check the category, else `preloved`.
  - kept: franchises 20+ years old (characters, shows, films: Star Wars, Disney, Hello Kitty) → `vintage`.

- **v0.2 · 2026-12-18:** after relabeling the pilot with v0.1.
  - designer gets **tiers**: tier A luxury houses at any price; tier B accessible luxury only at $150+; **fine jewelry** = precious metal/stone + $150+.
  - `brand_name` alone doesn't make an item minimal; only a brand **in the title** counts.
  - colors and materials (incl. jewelry metals and stones) count as descriptive detail.
  - **uniforms/workwear** join non-wearables and costumes at order 1 (`none`).
  - old brands without an era cue aren't vintage.
  - maximal list stays **closed**; added trash / trashy, whore / whores.
  - preloved has **no price cap**.
- **v0.1 · 2026-12-18:** first draft after the 40-title pilot. 7 labels: vintage, designer, athleisure, maximal, minimal, preloved (new), none. Fandom folded into vintage (20+ year franchises only). Streetwear moved to V2; its items route to designer (luxury streetwear brands), athleisure (athletic sneakers) or minimal / preloved (plain hoodies and tees). Inputs: title + category + brand + price.
- **pilot · 2026-12-18:** gut labels on 40 titles, using 6 working definitions. Found that vintage was being used for generic basics, price and brand were deciding labels, and fandom, streetwear and provocative styling had no clear home.

## Pilot Q&A (answered while relabeling with v0.1)

- **Accessible luxury (Coach, Michael Kors, Tory Burch, Kate Spade, Dooney & Bourke): designer or not?** Crystel: "Difficult to answer. I think the easiest would be to group them into luxury but I think this will skew the luxury bucket considering the accessibility cap. I'm wondering if creating a weighted priority logic for the 'luxury' bucket would work using price_usd or price_tier and brand_name and item_title." → became the tier A / tier B rule in v0.2.
- **Cosplay and costumes?** `none`.
- **Graphic tees with no fandom?** `preloved`.
- **Does a brand in `brand_name` only count for minimal?** First answered "check brand_name, then the title"; changed in v0.2: **no**, only a brand in the title counts (Amisu tank top, Express flare jeans stay `preloved`).
