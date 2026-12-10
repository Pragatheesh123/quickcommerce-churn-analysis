# Demo video script (3 minutes)

Record the screen with the dashboard open and speak over it. The times are rough guides.

**0:00-0:20 · The question**
"Quick-commerce apps spend a lot to win customers, and lose many of them quietly. I wanted to know three things: who is about to stop ordering, why Indian users say they leave, and what an app should do about it."

**0:20-0:45 · The data and the definition** (show the README data section)
"I used 3.4 million public Instacart orders from 206,000 customers, plus about 60,000 one- and two-star Play Store reviews of Zepto, Blinkit and Instamart. A customer counts as lapsed if their last order came after a gap of 30 days or more. That is 30.6% of customers. To be clear, it's a churn proxy: they went quiet for a month, the data can't show who left for good. The SQL runs in DuckDB and dbt, with 47 data tests."

**0:45-1:20 · Page 1: who lapses**
"Lapsing happens early. Almost half of customers with only 4 or 5 orders are lapsed, against 2% of heavy users. Customers with 10 orders or fewer are half of all customers, but 71% of the lapsed ones. Timing is the warning sign: people who usually wait three weeks between orders lapse more than six times as often as weekly buyers."

**1:20-1:55 · Page 2: can we spot them early?**
"My first model used each customer's whole history and scored 0.765 AUC. But it mostly learned that long recent gaps predict a long gap, which is nearly the answer itself. So I rebuilt it on the first 3 orders only. It's weaker, 0.656 AUC, but it warns early: the riskiest 10% lapse four times as often as the safest 10%: 50% against 12.5%. And the signal is simple: one 30-day gap early on takes the lapse rate from 24% to 41%. Logistic regression does as well as LightGBM, so that's the model I'd ship."

**1:55-2:20 · Page 3: how do we test a fix?**
"58% of customers who reach day 20 without an order go on to lapse, so day 20 is the moment to act. I designed, but did not run, an A/B test: a 'your usual items' reminder against no reminder, with the lapse rate as the metric and complaints as the guardrail. To detect a 2-point drop it needs 9,615 customers per group; a 1-point drop would need four times as many. The hours chart says when to send it, and the bundles what to put in it, but those are US 2017 data, so they are a starting point for India, not an answer."

**2:20-2:45 · Page 4: India reviews**
"In the Indian reviews, support and refunds are the top complaint on every app, from 23% on Blinkit to 59% on Instamart, compared over the same three months. Zepto's late-delivery complaints fell after May, while complaints about fees rose. These are keyword tags. I checked 200 by hand: they're right about 6 times in 10 overall, and better on refunds and late delivery, so I compare apps rather than exact levels."

**2:45-3:00 · Close**
"So: watch the gap from day 20, focus on the first 10 orders, and fix refunds before paying to win people back. The code, memo and an AI work log of the mistakes I caught are on GitHub."
