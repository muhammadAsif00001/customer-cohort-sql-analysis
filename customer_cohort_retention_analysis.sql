-- ============================================================================
-- Project: Customer Cohort Retention & RFM Revenue Segmentation (MySQL 8.0+)
-- Author: Asif Ali (github.com/muhammadAsif00001)
-- Techniques: CTEs, TIMESTAMPDIFF, Window Functions (FIRST_VALUE, NTILE)
-- ============================================================================

-- 1. Schema Definition
CREATE TABLE IF NOT EXISTS ecommerce_customers (
    customer_id VARCHAR(20) PRIMARY KEY,
    signup_date DATE NOT NULL,
    acquisition_channel VARCHAR(50),
    city_tier VARCHAR(20)
);

CREATE TABLE IF NOT EXISTS ecommerce_orders (
    order_id VARCHAR(20) PRIMARY KEY,
    customer_id VARCHAR(20) NOT NULL,
    order_date DATE NOT NULL,
    order_amount DECIMAL(10, 2) NOT NULL,
    order_status VARCHAR(20) DEFAULT 'Completed',
    FOREIGN KEY (customer_id) REFERENCES ecommerce_customers(customer_id)
);

-- 2. Monthly Customer Cohort Retention Matrix (Months 0 to 5)
WITH customer_cohorts AS (
    SELECT
        c.customer_id,
        DATE_FORMAT(c.signup_date, '%Y-%m-01') AS cohort_month,
        DATE_FORMAT(o.order_date, '%Y-%m-01') AS activity_month,
        TIMESTAMPDIFF(
            MONTH,
            DATE_FORMAT(c.signup_date, '%Y-%m-01'),
            DATE_FORMAT(o.order_date, '%Y-%m-01')
        ) AS month_number
    FROM ecommerce_customers c
    JOIN ecommerce_orders o
        ON c.customer_id = o.customer_id
    WHERE o.order_status = 'Completed'
),
cohort_counts AS (
    SELECT
        cohort_month,
        month_number,
        COUNT(DISTINCT customer_id) AS active_customers
    FROM customer_cohorts
    WHERE month_number BETWEEN 0 AND 5
    GROUP BY cohort_month, month_number
)
SELECT
    DATE_FORMAT(cohort_month, '%Y-%m') AS cohort,
    MAX(CASE WHEN month_number = 0 THEN active_customers END) AS cohort_size,
    ROUND(MAX(CASE WHEN month_number = 1 THEN active_customers END) * 100.0 /
          MAX(CASE WHEN month_number = 0 THEN active_customers END), 1) AS m1_retention_pct,
    ROUND(MAX(CASE WHEN month_number = 2 THEN active_customers END) * 100.0 /
          MAX(CASE WHEN month_number = 0 THEN active_customers END), 1) AS m2_retention_pct,
    ROUND(MAX(CASE WHEN month_number = 3 THEN active_customers END) * 100.0 /
          MAX(CASE WHEN month_number = 0 THEN active_customers END), 1) AS m3_retention_pct,
    ROUND(MAX(CASE WHEN month_number = 4 THEN active_customers END) * 100.0 /
          MAX(CASE WHEN month_number = 0 THEN active_customers END), 1) AS m4_retention_pct,
    ROUND(MAX(CASE WHEN month_number = 5 THEN active_customers END) * 100.0 /
          MAX(CASE WHEN month_number = 0 THEN active_customers END), 1) AS m5_retention_pct
FROM cohort_counts
GROUP BY cohort_month
ORDER BY cohort_month;

-- 3. RFM (Recency, Frequency, Monetary) Customer Segmentation Using NTILE(5)
WITH rfm_base AS (
    SELECT
        c.customer_id,
        c.acquisition_channel,
        DATEDIFF('2026-06-30', MAX(o.order_date)) AS recency_days,
        COUNT(o.order_id) AS frequency_orders,
        ROUND(SUM(o.order_amount), 2) AS monetary_value
    FROM ecommerce_customers c
    JOIN ecommerce_orders o
        ON c.customer_id = o.customer_id
    WHERE o.order_status = 'Completed'
    GROUP BY c.customer_id, c.acquisition_channel
),
rfm_scores AS (
    SELECT
        *,
        NTILE(5) OVER (ORDER BY recency_days DESC) AS r_score,
        NTILE(5) OVER (ORDER BY frequency_orders ASC) AS f_score,
        NTILE(5) OVER (ORDER BY monetary_value ASC) AS m_score
    FROM rfm_base
)
SELECT
    CASE
        WHEN r_score >= 4 AND f_score >= 4 AND m_score >= 4 THEN 'Champions'
        WHEN r_score >= 3 AND f_score >= 3 THEN 'Loyal Customers'
        WHEN r_score <= 2 AND f_score >= 3 THEN 'At Risk High-Value'
        WHEN r_score >= 4 AND f_score = 1 THEN 'Recent First-Time Buyers'
        ELSE 'Needs Nurturing'
    END AS customer_segment,
    COUNT(*) AS customer_count,
    ROUND(AVG(recency_days), 1) AS avg_recency_days,
    ROUND(AVG(frequency_orders), 2) AS avg_orders,
    ROUND(SUM(monetary_value), 2) AS total_segment_revenue,
    ROUND(SUM(monetary_value) * 100.0 / SUM(SUM(monetary_value)) OVER (), 2) AS revenue_share_pct
FROM rfm_scores
GROUP BY customer_segment
ORDER BY total_segment_revenue DESC;

-- 4. Acquisition Channel LTV & Repeat Purchase Efficiency
SELECT
    c.acquisition_channel,
    COUNT(DISTINCT c.customer_id) AS acquired_customers,
    COUNT(o.order_id) AS total_orders,
    ROUND(COUNT(o.order_id) * 1.0 / COUNT(DISTINCT c.customer_id), 2) AS orders_per_customer,
    ROUND(SUM(o.order_amount) / COUNT(DISTINCT c.customer_id), 2) AS avg_ltv_inr
FROM ecommerce_customers c
JOIN ecommerce_orders o
    ON c.customer_id = o.customer_id
WHERE o.order_status = 'Completed'
GROUP BY c.acquisition_channel
ORDER BY avg_ltv_inr DESC;
