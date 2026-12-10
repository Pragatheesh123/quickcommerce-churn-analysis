# Memo: keeping quick-commerce customers from drifting away

**To:** Head of Growth / Retention · **From:** Pragatheesh · **Date:** December 2026
**Data:** 3.4M Instacart orders from 206,209 customers (US, 2017, public), plus 59,677 one- and two-star Play Store reviews of Zepto, Blinkit and Instamart (Dec 2025 - Dec 2026).
**Lapsed** = the customer's latest order came after a gap of 30 days or more (a churn proxy: they went quiet for a month, the data cannot show who left for good). 30.6% of customers are lapsed.

## Three findings

1. **Customers lapse early, not late.** 47.1% of customers with 4-5 orders are lapsed, against 2.4% of those with 41-100 orders. Customers with 10 or fewer orders are half of all customers (50.7%) but 71.2% of lapsed customers.
2. **Timing warns you; the basket does not.**
   - 55.2% of customers who usually wait 22-30 days between orders are lapsed, against 8.4% of weekly buyers.
   - Among customers with 11+ orders, the last three gaps before a lapse are 2.0-3.8 days longer than their own average.
   - Basket size and product mix barely differ once order count is held equal.
   - The warning shows in the first 3 orders. Customers with a 30+ day gap among them lapse at 40.6% (one gap) or 50.0% (two), against 23.5% with none. A model on the first 3 orders finds a top 10% in which 49.6% lapse (ROC-AUC 0.656; logistic regression does as well).
3. **Indian customers complain most about getting problems fixed.** Support and refunds are the top complaint for every app, compared over the same months (Sep-Nov 2026): 59.0% of Instamart, 46.5% of Zepto and 23.3% of Blinkit complaints. After that come quality for Zepto, and prices and fees for Blinkit. Instamart's sample is small (334 complaints).

## Three actions

1. **Watch the gap every day.** Flag any customer who reaches day 20 without an order: 58.1% of them go on to lapse. Start with the "Drifting" group (latest gap 21-29 days, 11.0% of customers).
2. **Spend win-back effort on the first 10 orders**, where most lapses happen. Flag a new customer whose second or third order comes 30+ days after the one before. Use a reminder of the customer's usual items, plus a recipe bundle. The strongest pairs are recipe ingredients, such as a salsa kit (cilantro, jalapeño, lime, onion), hummus and pita, or beans and corn.
3. **Fix refunds and support before buying customers back.** Win-back offers will not hold if the next problem goes unanswered. This is a judgement: the reviews and the order data are not linked.

Also: 71.6% of orders arrive between 09:00 and 17:59, so staff and restock for that window.

## What to test next

An A/B test (designed, not run). The treatment is a "your usual items" reminder at day 20 with no order; the control gets no reminder. The success metric is the lapse rate at day 30.

| Smallest drop worth detecting | Customers per group | Total |
| --- | --- | --- |
| 3 points (58.1% to 55.1%) | 4,285 | 8,570 |
| **2 points (recommended)** | **9,615** | **19,230** |
| 1 point | 38,347 | 76,694 |

## Limits

- The order data is US data from 2017, so use the method rather than the exact numbers for an Indian app.
- Reviews over-represent unhappy users. The shares describe complaints, not all users.
- The day-20 reminder, the 09:00-18:00 timing and the bundles are ideas to test, not results: they were never tried together.
- Review themes come from keyword rules: precision 0.62, recall 0.71 on 105 hand-checked reviews. They over-count "no reason given", so compare apps more than exact levels.
