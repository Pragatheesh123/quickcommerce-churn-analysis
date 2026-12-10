# LinkedIn post (draft)

Every number comes from the notebooks. Post it only after the dashboard is built.

---

Why do quick-commerce customers stop ordering? I built a project to find out, and here is what the data says.

I analysed 3.4M grocery orders from 206,000 customers (public Instacart data) and 59,677 one- and two-star Play Store reviews of Zepto, Blinkit and Instamart.

🔹 Customers lapse early. Almost half of customers with only 4-5 orders had lapsed, against 2% of heavy users.
🔹 Timing is the warning sign, not the basket. Customers who usually wait three weeks between orders lapse more than six times as often as weekly buyers.
🔹 My lapse-risk model (LightGBM + SHAP) finds a top 10% in which 61% lapse, twice the average. A plain logistic regression came within 0.011 AUC, which taught me to always build the baseline first.
🔹 In the Indian reviews, support and refunds are the top complaint on every app (24-57% of complaints).
🔹 I designed an A/B test for a day-20 reminder: 9,615 customers per group to detect a 2-point drop.

What I'd tell an app: watch the gap from day 20, focus on the first 10 orders, and fix refunds before paying to win people back.

Built with SQL (DuckDB + dbt, 49 data tests), Python and Power BI. I used AI throughout and logged every mistake it made and how it was caught: 27 so far.

Code, memo and dashboard: https://github.com/Pragatheesh123/quickcommerce-churn-analysis

#DataAnalytics #SQL #Python #PowerBI #QuickCommerce
