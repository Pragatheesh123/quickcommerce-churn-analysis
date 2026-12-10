-- one row per complaint review (1-2 stars) from Zepto, Blinkit or Instamart, in Latin script
-- each theme is a keyword rule on the lower-case text; a review can have several themes
-- no_reason = none of the 9 themes matched
with r as (
    select review_id, app_label, rating, review_month, lower(text) as t
    from {{ ref('stg_reviews') }}
    where is_complaint and app_label is not null and not is_hindi_script
),
tagged as (
    select
        review_id, app_label, rating, review_month,
        regexp_matches(t, 'late|delay|wait|hour|\bhrs?\b|[0-9]+ ?min|on time|slow|\bder\b|der se|der lag') as late_delivery,
        regexp_matches(t, 'missing|miss |missed|not received|didn.?t (receive|get)|did not (receive|get)|never (received|delivered)|wrong (item|product|order)|different (item|product)|incorrect (item|product)|instead of|half of the items') as missing_wrong_item,
        regexp_matches(t, 'expir|rotten|spoil|stale|damage|broken|leak|melt|quality|fresh|insect|cockroach|worm|fung|curdl|kharab|unhygien|hygien|dirty|smell|tamper|packag|seal') as quality_damaged,
        regexp_matches(t, 'refund|customer (care|support|service)|support|helpline|help line|chat ?bot|\bbot\b|executive|complain|contact|no one|nobody|e-?mail|\bmail\b|return|replace|exchange|call') as refund_support,
        regexp_matches(t, 'price|cost|expensive|overcharg|charge|\bfees?\b|surge|handling|free delivery|minimum (order|amount)|coupon|offer|discount|cashback|cash back|\bmrp\b|\brates?\b|\btip\b|paisa|mehenga|mehnga') as price_fees,
        regexp_matches(t, 'crash|bug|glitch|login|log in|\botp\b|not working|error|loading|payment|debited|deducted|\bupi\b|address|location|\bmap\b|server|update|account|blocked|cash on delivery|\bcod\b|not opening|slow app|search') as app_payment,
        regexp_matches(t, 'rude|behavio|misbehav|delivery (boy|guy|person|partner|agent|executive|man)|rider|driver|abus|shout|badtameez|badsaluki|attitude') as delivery_partner,
        regexp_matches(t, 'out of stock|no stock|not available|unavailable|availability|unserviceable|not serviceable|not deliver(ing)? (to|in|at)|stopped deliver|no service in') as stock_availability,
        regexp_matches(t, 'cancel') as order_cancelled
    from r
)
select
    *,
    not (late_delivery or missing_wrong_item or quality_damaged or refund_support or price_fees
         or app_payment or delivery_partner or stock_availability or order_cancelled) as no_reason
from tagged
