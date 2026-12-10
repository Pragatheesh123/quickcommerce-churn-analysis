# LinkedIn post (draft)

Every number comes from the notebooks. Post it only after the dashboard is built.

---

Why do quick-commerce customers stop ordering? I built a project to find out, and here is what the data says.

I analysed 3.4M grocery orders from 206,000 customers (public Instacart data) and 59,677 one- and two-star Play Store reviews of Zepto, Blinkit and Instamart.

🔹 Customers lapse early. Customers with 10 orders or fewer are half the base but 71% of those who went quiet for 30+ days.
🔹 Timing is the warning sign, not the basket. Customers who usually wait three weeks between orders lapse more than six times as often as weekly buyers.
🔹 My first model scored 0.765 AUC, but it mostly learned that long gaps predict a long gap. Rebuilt on each customer's first 3 orders only, it drops to 0.656, and it is more useful: one 30-day gap early on takes the lapse rate from 24% to 41%.
🔹 In the Indian reviews, support and refunds are the top complaint on every app (23-59% of complaints, same months for every app).
🔹 I designed an A/B test for a day-20 reminder: 9,615 customers per group to detect a 2-point drop.

What I'd tell an app: watch the gap from day 20, focus on the first 10 orders, and fix refunds before paying to win people back.

Built with SQL (DuckDB + dbt, 47 data tests), Python and Power BI. I used AI throughout and logged every mistake it made and how it was caught: 56 so far.

Code, memo and dashboard: https://github.com/Pragatheesh123/quickcommerce-churn-analysis

#DataAnalytics #SQL #Python #PowerBI #QuickCommerce
