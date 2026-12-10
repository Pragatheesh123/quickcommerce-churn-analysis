# Data collection notes

## Layer A: Play Store reviews

- Terms checked (10 Dec 2026, after collection):
  - Google Play Terms of Service (dated 14 Oct 2026): no clause on scraping or automated access. It does say "You must not collect or harvest any personal data of any user of Google Play ... including account names". We store no names; review IDs are hashed.
  - Google Terms of Service (effective 30 Jul 2026, India): forbids "using automated means to access content from any of our services in violation of the machine-readable instructions on our web pages (for example, robots.txt files ...)", and lists "scraping content that doesn't belong to you" as a reason Google may suspend access.
  - play.google.com/robots.txt disallows `/store/getreviews` and `/store/search`. google-play-scraper calls `/_/PlayStoreUi/data/batchexecute` instead, which robots.txt does not name. So it is not blocked word for word, but Google clearly does not want reviews crawled.
  - **Decision (Pragatheesh, 10 Dec 2026): keep the reviews.** Conditions: raw review text is never published (data/raw stays git-ignored); the README, memo and dashboard show only counts, shares and short paraphrased examples; no further collection runs; this grey area is stated openly in the README.
- Run date: 10 Dec 2026
- Package ids (checked on the Play Store): Zepto `com.zeptoconsumerapp`, Blinkit `com.grofers.customerapp`, Swiggy `in.swiggy.android`
- Settings: country = in, lang = en, sort = newest, cut-off = 2025-12-01, 200 per request, 1 second pause
- Run 1 (cap 20,000 per app): every app hit the cap within weeks (Blinkit reached back only to 2026-11-21). Replaced by run 2
- Run 2 (cap 150,000 per app, 12:15-13:24): Zepto 81,683 (from 2025-12-01, reached the cut-off), Blinkit 150,000 (from 2026-08-18, cap reached), Swiggy 150,000 (from 2025-12-28, cap reached). All end 2026-12-09. Total 381,683, about 41 MB of Parquet
- Checks: review_id unique in every file; ratings only 1-5; no empty text; no name or image columns saved
- Problems: Blinkit covers only Aug-Dec 2026 (about 40k reviews a month). Swiggy reviews still mix food and Instamart

## Layer B: price snapshot

- Terms checked per app (10 Dec 2026, automated fetch):
  - Blinkit: blinkit.com/terms and blinkit.com/robots.txt both returned 403 to an automated fetch. Not checked. **Read the terms by hand in a browser.**
  - Zepto: terms page returned no readable text (built by script). robots.txt allows everything (`User-agent: * / Allow: /`). **Read the terms by hand.**
  - Swiggy / Instamart: terms page returned only its title (built by script). robots.txt disallows `/product`, `/product-category` and `/category/*`, with no Instamart-specific rule. **Read the terms by hand.**
  - Decision per app: [TBD]
- Basket: `data/reference/basket.csv`, 100 items drafted 10 Dec 2026. Each item still needs checking on all three apps (same brand and pack size). The 6 `fresh` items (eggs, onion, potato, tomato, banana) are store brands and cannot be brand-matched; compare them by pack size only, or drop them
- Run date and time: [TBD]
- City: Chennai (decided 10 Dec 2026)
- Pincodes: `data/reference/pincodes.csv`, 4 central (T. Nagar 600017, Adyar 600020, Anna Nagar 600040, Perambur 600011) and 4 outer (Velachery 600042, Sholinganallur 600119, Porur 600116, Ambattur 600053). Still to check: all three apps deliver to each pincode. If one doesn't, swap in a nearby pincode and note it here
- Method (Apify or Playwright): [TBD]
- Rows collected, items matched on all three apps: [TBD]
- Problems: [TBD]
