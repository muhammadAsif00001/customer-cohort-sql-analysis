# Customer Cohort & Revenue Retention Analysis (SQL & MySQL)

**Author:** Asif Ali | [GitHub Profile](https://github.com/muhammadAsif00001) | `Asifkhan07600@gmail.com`

## 1. Business Objective
Acquiring new e-commerce customers is 4–5x more expensive than retaining existing buyers. Using relational SQL (`MySQL 8.0+`), this analysis tracks **600 customers** and **1,541 completed orders** to measure Month-1 through Month-5 cohort retention decay, segment customers via **RFM scoring**, and evaluate channel-level Lifetime Value (LTV).

## 2. SQL Techniques Demonstrated
- **Common Table Expressions (CTEs):** Multi-stage transformation from raw order logs to cohort index alignment (`TIMESTAMPDIFF`).
- **Window Functions:** `NTILE(5)` for quantile-based RFM scoring and `SUM(...) OVER ()` for dynamic revenue share percentages.
- **Conditional Pivot Aggregation:** Building a clean Month-0 to Month-5 retention matrix directly in SQL.

## 3. Key Findings & Recommendations
1. **Critical Drop-Off Window:** The steepest churn occurs between **Month 0 and Month 1 (~54% drop-off)**; customers who place a second order by Day 45 retain at nearly double the baseline rate in Months 3–5.
2. **RFM Revenue Concentration:** `Champions` and `Loyal Customers` account for over half of cumulative revenue—triggering automated win-back offers for `At Risk High-Value` customers protects recurring cash flow.

## 4. Repository Structure
- `customer_cohort_retention_analysis.sql` — Complete DDL schema, cohort retention pivot query, RFM segmentation query, and channel LTV breakdown.
- `ecommerce_customers.csv` — Customer dimension table (`customer_id`, `signup_date`, `acquisition_channel`, `city_tier`).
- `ecommerce_orders.csv` — Order fact table (`order_id`, `customer_id`, `order_date`, `order_amount`, `order_status`).
