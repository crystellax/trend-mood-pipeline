# MerRec profile: May 2023 slice
Source: Mercari MerRec on Hugging Face (CC BY-NC 4.0). Slice: first 10 of 312 files in folder 20230501 (about 3% of May; 720 MB on disk).

## Shape
- 5,704,698 event rows, 25 columns.
- Dates: 2023-05-01 to 2023-05-31. Files are not ordered by date, so the slice spreads across the whole month.
- Timestamps include time of day (24 distinct hours, 31 distinct days).
- 3,368,229 distinct items, about 1.7 rows per item. Items are too sparse to trend individually; analyze groups (domain, category, brand, price tier) by week.
- Dataset grows month to month: 312 files (May) to 409 files (Oct).

## Event types (funnel)
| Event | Count | Share of views |
| --- | --- | --- |
| item_view | 4,834,943 | 100% |
| item_like | 716,669 | 14.8% |
| item_add_to_cart_tap | 93,714 | 1.9% |
| offer_make | 39,789 | 0.8% |
| buy_start | 13,607 | 0.28% |
| buy_comp | 5,976 | 0.12% |
- 44% of started checkouts complete (checkout abandonment about 56%).
- offer_make (haggling) is a possible price-sensitivity signal (backlog).

## Data quality
- About 19% of rows have no brand (all categories).
- 107 rows in Arts & Crafts have a blank subcategory (not used in v1).
- Category names are case-sensitive: "Travel & Luggage" vs "Daily & travel items".

## Filter (v1 domains)
| Domain | Rows | Definition |
| --- | --- | --- |
| fashion | 2,541,975 | Women, Men, plus Vintage clothing/bags/accessories/jewelry and Sports apparel/footwear |
| beauty | 346,746 | All of Beauty |
| travel | 31,251 | Other > Daily & travel items, Travel & Luggage |
| handmade | 17,905 | Handmade > Clothing, Accessories, Bags and purses, Jewelry |
- Totals reconcile with the category profile.

## Limitations
- 10 files is about 3% of May. Purchases (5,976 total) are too few for weekly trends in small domains; use views and likes as the main signal until more files are downloaded.
- Seller-entered data: brands and categories can be wrong or missing.

## Funnel rates by domain (BQ)

- Domain	Like rate (likes ÷ views)	View → purchase	Checkouts completed
- Beauty	19.9%	0.24%	47%
- Travel	13.5%	0.17%	54%
- Fashion	13.4%	0.08%	44%
- Handmade	13.8%	0.08%	40% (12 of 30)