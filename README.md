# E-Commerce Supply Chain & Customer Churn Analytics

## Project Overview
An end-to-end analytics project evaluating **96,478 delivered orders** (`R$ 15.42M` total revenue) from the Brazilian Olist e-commerce dataset (2016–2018) to identify why customer retention is low and how regional delivery delays impact customer sentiment.

**Tech Stack:** Python (`Pandas`, `SQLAlchemy`) · MySQL · Tableau Public

## Key Insights (SQL Analysis)
- **Customer Retention:** Out of 93,358 delivered customers, only 2,801 bought again (3.00% repeat purchase rate). 97% of customers churn after their first order.

- **Delivery Impact on Customer Satisfaction:** While 93.34% of delivered orders (89,443 orders) arrived on time or early with an average delivery time of 10.5 days and a strong 4.29-star rating, the 6.66% of orders that arrived late (6,381 orders) took an average of 33.4 days and saw review scores plummet by over 2 full stars to 2.27.


- **Regional Delivery Bottlenecks:** Among states with 500+ orders, Maranhão (MA) had the worst late-delivery rate at 17.43% (21.1 avg delivery days), while Pará (PA) had the slowest overall transit at 23.3 days. However, Rio de Janeiro (RJ) represents the highest-impact bottleneck: its 12.11% late rate across 12,350 orders generated 1,495 late deliveries—nearly a quarter of all late orders nationwide.

- **Customer Lifetime Value (LTV):** Repeat buyers (2,801 customers) spend an average of R$ 308.59—nearly double (1.92x) the R$ 160.76 average of one-time buyers (90,556 customers). Despite representing just 3.00% of customers, repeat buyers contribute 5.6% of total revenue (R$ 864.36K vs. R$ 14.56M from one-time buyers).

## Interactive Dashboard (Tableau Public)

**[View Live Interactive Dashboard on Tableau Public](https://public.tableau.com/app/profile/jaspinder.singh5120/viz/OlistSupplyChainDashboard/OlistExecutiveDashboard?publish=yes)**

![Olist E-Commerce Dashboard](images/dashboard.png)

### Dashboard Highlights
* **KPI Banner:** Tracks Total Revenue (`R$ 15.42M`), Total Delivered Orders (`96,478`), Repeat Purchase Rate (`3.00%`), Late Delivery Rate (`6.77%`), and Avg. Review Score (`4.16 / 5.00`).
* **Interactive Cross-Filtering:** Clicking any state in **State Delivery Bottlenecks** (such as `BA` at `12.16%` or `RJ` at `12.11%`), or any bar in **Delivery vs Reviews** and **Customer Value Comparison**, dynamically updates the entire dashboard.

## Data Quality & Modeling Notes
* **Timestamp vs. Calendar-Day Alignment:** Estimated delivery dates in the raw dataset default to midnight (`00:00:00`), which falsely flags same-day deliveries as late when compared against exact delivery timestamps. Delivery status was standardized to calendar days (`Days Late > 0`) so SQL and Tableau metrics reconcile.
* **Orphan Payment Record:** 1 delivered order from September 2016 had no matching row in `payments.csv`. Using Tableau Relationships preserved this order for accurate delivery and order counts without distorting total revenue.

## Actionable Recommendations
* **Audit Carriers in RJ & BA:** Prioritize third-party logistics renegotiations in Rio de Janeiro (`12.11%` late rate) and Bahia (`12.16%`) to close the gap toward São Paulo (`4.49%`) and Paraná (`4.04%`), directly protecting review scores.
* **Post-Delivery Retention Loop:** Trigger targeted second-order incentives (free shipping or discount vouchers) within 14–30 days for satisfied on-time buyers (4–5 star reviews) to lift the `3.00%` repeat purchase rate.
* **Proactive Delay Alerts:** Send automated notifications before the estimated delivery window expires to soften the 2-star review penalty on late shipments.