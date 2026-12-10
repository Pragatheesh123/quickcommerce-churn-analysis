# Data collection notes

## Layer A: Play Store reviews

- Terms checked: [TBD]
- Run date: 10 Dec 2026
- Package ids (checked on the Play Store): Zepto `com.zeptoconsumerapp`, Blinkit `com.grofers.customerapp`, Swiggy `in.swiggy.android`
- Settings: country = in, lang = en, sort = newest, cut-off = 2025-12-01, 200 per request, 1 second pause
- Run 1 (cap 20,000 per app): every app hit the cap within weeks (Blinkit reached back only to 2026-11-21). Replaced by run 2
- Run 2 (cap 150,000 per app, 12:15-13:24): Zepto 81,683 (from 2025-12-01, reached the cut-off), Blinkit 150,000 (from 2026-08-18, cap reached), Swiggy 150,000 (from 2025-12-28, cap reached). All end 2026-12-09. Total 381,683, about 41 MB of Parquet
- Checks: review_id unique in every file; ratings only 1-5; no empty text; no name or image columns saved
- Problems: Blinkit covers only Aug-Dec 2026 (about 40k reviews a month). Swiggy reviews still mix food and Instamart

## Layer B: price snapshot

- Terms checked per app (Blinkit, Zepto, Instamart): [TBD]
- Run date and time: [TBD]
- Pincodes: [TBD]
- Method (Apify or Playwright): [TBD]
- Rows collected, items matched on all three apps: [TBD]
- Problems: [TBD]
