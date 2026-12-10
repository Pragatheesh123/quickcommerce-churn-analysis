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
- Instamart filter (decided 10 Dec 2026): Swiggy reviews mentioning "instamart" or "grocer" (1,861 reviews, 1,514 complaints). The looser list (also milk, vegetable, fruit) was rejected because it matched food reviews such as "veg biryani"
- Hindi-script reviews (0.6% of complaints) are left out of the theme analysis; Hinglish in Latin script is kept but mostly missed by the English keyword rules

## Hand labels (Week 5, local only)

Stored in `data/raw/labels/` (git-ignored, because the files contain review text):
- `theme_labels.csv`: 200 complaint reviews (per app 50 one-star + 16-17 two-star), drawn in a fixed order by `hash(review_id)` after the tagger rules were frozen. Themes drafted by Claude by reading each review. `order_cancelled` = 1 where the complaint is about the app cancelling the order (first noted as `cancel_note`, made the 10th theme on 10 Dec 2026; the 3 reviews whose only complaint was the cancellation moved from `no_reason` to 0)
- `instamart_filter_check.csv`: 100 reviews the Instamart filter kept; `is_instamart` = 0 where the review is mainly about food delivery. Drafted by Claude; all 100 checked by hand by Pragatheesh on 10 Dec 2026 (no changes): 87 are about Instamart.
- **Done (10 Dec 2026):** Pragatheesh checked all 200 theme labels (4 corrected) and all 100 filter rows (none corrected) with `scripts/check_labels.py` and `scripts/check_filter.py`. Notebook 06 uses the human-checked labels.
- Known overlap risk: the 200 reviews read to design the themes could not be re-drawn (DuckDB's random order is not repeatable), so about 2-3 Instamart reviews may appear in both sets

## Layer B: price snapshot — DROPPED (10 Dec 2026)

Not collected. All three apps' terms of use forbid collecting prices. Summary of the clauses (as read by a separate Claude session on 10 Dec 2026; **not yet confirmed by Pragatheesh against the live pages**; confirm the wording before quoting it anywhere public):

- **Blinkit** (terms last updated February 2026): access is licensed "for personal use only", and the licence excludes "any collection, use or derivative use of ... product listings, descriptions, or prices", as well as data mining and robots.
- **Zepto** (version 1.5, 20 August 2026, clause 10.4): no robots, spiders or other automatic tools, "or any similar or equivalent manual process", to access, acquire, copy or monitor any part of the platform. Clause 10.2 bans copying the platform for commercial purposes.
- **Swiggy / Instamart**: near-identical wording to Zepto, naming "page-scrape" and manual copying. A newer section allows AI assistants only for browsing, ordering and managing your own account, not data collection.

Automated fetches could not read these pages (Blinkit returned 403; Zepto and Swiggy build their text with scripts). Their robots.txt files: Zepto allows everything; Swiggy disallows `/product`, `/product-category` and `/category/*`.

**Decision:** drop Layer B entirely (PRD v1.2), following section 14: drop an app whose terms forbid collection and never work around it. Neither Apify nor copying prices by hand changes this. The draft basket (100 items) and Chennai pincode list were deleted from the repo (still in git history). The only legitimate route would be written permission from each company, listed under Next steps in the README.
