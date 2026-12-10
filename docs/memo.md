# Memo: keeping quick-commerce customers from drifting away

**To:** Head of Growth / Retention · **From:** Pragatheesh · **Date:** December 2026
**Data:** 3.4M Instacart orders from 206,209 customers (US, 2017, public), plus 59,677 one- and two-star Play Store reviews of Zepto, Blinkit and Instamart (Dec 2025 - Dec 2026).
**Lapsed** = the customer's latest order came after a gap of 30 days or more. 30.6% of customers are lapsed.

## Three findings

1. **Customers lapse early, not late.** 47.1% of customers with 4-5 orders are lapsed, against 2.4% of those with 41-100 orders. Customers in their first 10 orders make up 71.2% of all lapsed customers.
2. **Timing warns you; the basket does not.**
   - 55.2% of customers who usually wait 22-30 days between orders are lapsed, against 8.4% of weekly buyers.
   - Among customers with 11+ orders, the last three gaps before a lapse are 2.0-3.8 days longer than their own average.
   - Basket size and product mix barely differ once order count is held equal.
   - A risk model finds a top 10% in which 61% lapse, twice the 31% average. A simple model does almost as well (ROC-AUC 0.754 vs 0.765), so the signal is simple.
3. **Indian customers complain most about getting problems fixed.** Support and refunds are the top complaint for every app: 45.3% of Zepto, 56.9% of Instamart and 23.6% of Blinkit complaints. After that come quality and late delivery for Zepto, and prices and fees for Blinkit.

## Three actions

1. **Watch the gap every day.** Flag any customer who reaches day 20 without an order: 58.1% of them go on to lapse. Start with the "Drifting" group (latest gap 21-29 days, 11.0% of customers).
2. **Spend win-back effort on the first 10 orders**, where most lapses happen. Use a reminder of the customer's usual items, plus a recipe bundle. The strongest pairs are recipe ingredients, such as a salsa kit (cilantro, jalapeño, lime, onion), hummus and pita, or beans and corn.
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
- Review themes come from keyword rules. Their accuracy is provisional until the hand-check is done: [TBD].
