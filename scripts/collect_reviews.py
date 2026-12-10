# Collects public Play Store reviews (India, English) for Zepto, Blinkit and Swiggy
# Keeps only the fields in PRD section 4.2, no reviewer names or images
# Saves one parquet file per app in data/raw/reviews/
import hashlib
import os
import time
from datetime import datetime
import pandas as pd
from google_play_scraper import reviews, Sort

# check these package ids on the Play Store before running
apps = {"zepto": "com.zeptoconsumerapp", "blinkit": "com.grofers.customerapp", "swiggy": "in.swiggy.android"}
cutoff = datetime(2025, 12, 1)
max_reviews = 150000  # 20000 only reached back a few weeks, raised to try to cover 12 months
os.makedirs("data/raw/reviews", exist_ok=True)

for app_name, app_id in apps.items():
    rows = []
    token = None
    done = False
    while not done:
        result, token = reviews(app_id, lang="en", country="in", sort=Sort.NEWEST, count=200, continuation_token=token)
        for r in result:
            if r["at"] < cutoff:
                done = True
                break
            rows.append({
                "review_id": hashlib.sha256(r["reviewId"].encode()).hexdigest(),
                "app": app_name,
                "rating": r["score"],
                "text": r["content"],
                "date": r["at"],
                "app_version": r["reviewCreatedVersion"],
                "thumbs_up_count": r["thumbsUpCount"],
            })
        if len(rows) >= max_reviews or token is None or len(result) == 0:
            done = True
        time.sleep(1)  # go slow
    df = pd.DataFrame(rows).drop_duplicates("review_id")
    df["collected_at"] = datetime.now()
    df.to_parquet(f"data/raw/reviews/{app_name}.parquet", index=False)
    print(app_name, len(df), "reviews, earliest:", df["date"].min())
