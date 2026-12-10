# Demo video script (3 minutes)

Record the screen with the dashboard open and speak over it. The times are rough guides.

**0:00-0:20 · The question**
"Quick-commerce apps spend a lot to win customers, and lose many of them quietly. I wanted to know three things: who is about to stop ordering, why Indian users say they leave, and what an app should do about it."

**0:20-0:45 · The data and the definition** (show the README data section)
"I used 3.4 million public Instacart orders from 206,000 customers, plus about 60,000 one- and two-star Play Store reviews of Zepto, Blinkit and Instamart. A customer counts as lapsed if their last order came after a gap of 30 days or more. That is 30.6% of customers. The SQL runs in DuckDB and dbt, with 49 data tests."

**0:45-1:20 · Page 1: who lapses**
"Lapsing happens early. Almost half of customers with only 4 or 5 orders are lapsed, against 2% of heavy users. 71% of lapsed customers had 10 orders or fewer. Timing is the warning sign: people who usually wait three weeks between orders lapse more than six times as often as weekly buyers."

**1:20-1:55 · Page 2: who is at risk now**
"I trained a LightGBM model, and a logistic regression as the baseline, on orders before each customer's last one, so there is no leakage. The riskiest 10% lapse at 61%, twice the average. The honest part: the simple model is almost as good, 0.754 against 0.765 AUC. The signal is simple: few orders and growing gaps. SHAP shows that customer by customer."

**1:55-2:20 · Page 3: what to stock and push**
"About 72% of orders come between 9 and 6, and every department follows the same clock. The best bundles are recipes: salsa ingredients, hummus and pita, beans and corn. I designed, but did not run, an A/B test: a reminder at day 20. It needs about 9,600 customers per group to detect a 2-point drop."

**2:20-2:45 · Page 4: India reviews**
"In the Indian reviews, support and refunds are the top complaint on every app, from 24% on Blinkit to 57% on Instamart. Zepto's late-delivery complaints fell after May, while complaints about fees rose. These are keyword tags, and I'm checking their accuracy against hand labels."

**2:45-3:00 · Close**
"So: watch the gap from day 20, focus on the first 10 orders, and fix refunds before paying to win people back. The code, memo and an AI work log of the mistakes I caught are on GitHub."
