# Data collection notes

## Layer A: Play Store reviews

- Terms checked: [TBD]
- Run date: 10 Dec 2026
- Package ids (checked on the Play Store): Zepto `com.zeptoconsumerapp`, Blinkit `com.grofers.customerapp`, Swiggy `in.swiggy.android`
- Settings: country = in, lang = en, sort = newest, cut-off = 2025-12-01, max 20,000 per app, 200 per request, 1 second pause
- Rows: Zepto 20,000 (from 2026-08-26), Blinkit 20,000 (from 2026-11-21), Swiggy 20,000 (from 2026-10-12). All end 2026-12-09
- Checks: review_id unique in every file; ratings only 1-5; no name or image columns saved
- Problems: the 20,000 cap was reached long before the 12-month cut-off for every app. Blinkit covers only about 3 weeks, so a month-by-month trend is not possible yet. Swiggy reviews still mix food and Instamart

## Layer B: price snapshot

- Terms checked per app (Blinkit, Zepto, Instamart): [TBD]
- Run date and time: [TBD]
- Pincodes: [TBD]
- Method (Apify or Playwright): [TBD]
- Rows collected, items matched on all three apps: [TBD]
- Problems: [TBD]
