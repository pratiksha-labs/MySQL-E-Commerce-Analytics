-- Customer Analytics Queries - MySQL Version
-- MySQL 8.0+

USE ecommerce_analytics;

-- ============================================
-- QUERY 1: Top 10 Customers by Lifetime Value
-- ============================================

SELECT 
    customer_id,
    customer_name,
    customer_email,
    customer_segment,
    total_lifetime_value,
    last_purchase_date
FROM customers
WHERE is_active = 1
ORDER BY total_lifetime_value DESC
LIMIT 10;

-- ============================================
-- QUERY 2: Customer Retention Rate by Cohort
-- ============================================

WITH first_purchase AS (
    SELECT 
        customer_id,
        DATE_FORMAT(MIN(order_date), '%Y-%m-01') as cohort_month
    FROM orders
    WHERE order_status = 'COMPLETED'
    GROUP BY customer_id
),
monthly_activity AS (
    SELECT 
        fp.cohort_month,
        DATE_FORMAT(o.order_date, '%Y-%m-01') as activity_month,
        COUNT(DISTINCT o.customer_id) as active_customers
    FROM first_purchase fp
    JOIN orders o ON fp.customer_id = o.customer_id
    WHERE o.order_status = 'COMPLETED'
    GROUP BY fp.cohort_month, DATE_FORMAT(o.order_date, '%Y-%m-01')
)
SELECT 
    cohort_month,
    activity_month,
    active_customers,
    FIRST_VALUE(active_customers) OVER (
        PARTITION BY cohort_month 
        ORDER BY activity_month
    ) as cohort_size,
    ROUND(
        active_customers / 
        FIRST_VALUE(active_customers) OVER (PARTITION BY cohort_month ORDER BY activity_month) * 100, 
        2
    ) as retention_rate
FROM monthly_activity
WHERE cohort_month >= DATE_SUB(CURDATE(), INTERVAL 12 MONTH)
ORDER BY cohort_month, activity_month;

-- ============================================
-- QUERY 3: Customer Churn Analysis
-- ============================================

SELECT 
    customer_segment,
    COUNT(*) as total_customers,
    SUM(CASE WHEN last_purchase_date < DATE_SUB(CURDATE(), INTERVAL 90 DAY) THEN 1 ELSE 0 END) as churned_customers,
    ROUND(
        SUM(CASE WHEN last_purchase_date < DATE_SUB(CURDATE(), INTERVAL 90 DAY) THEN 1 ELSE 0 END) / 
        COUNT(*) * 100, 
        2
    ) as churn_rate
FROM customers
WHERE is_active = 1
GROUP BY customer_segment
ORDER BY churn_rate DESC;

-- ============================================
-- QUERY 4: Customer Lifetime Value Distribution
-- ============================================

SELECT 
    CASE 
        WHEN total_lifetime_value >= 5000 THEN '$5000+'
        WHEN total_lifetime_value >= 2000 THEN '$2000-$4999'
        WHEN total_lifetime_value >= 500 THEN '$500-$1999'
        WHEN total_lifetime_value >= 100 THEN '$100-$499'
        ELSE '$0-$99'
    END as ltv_range,
    COUNT(*) as customer_count,
    ROUND(AVG(total_lifetime_value), 2) as avg_ltv,
    SUM(total_lifetime_value) as total_ltv
FROM customers
WHERE is_active = 1
GROUP BY 
    CASE 
        WHEN total_lifetime_value >= 5000 THEN '$5000+'
        WHEN total_lifetime_value >= 2000 THEN '$2000-$4999'
        WHEN total_lifetime_value >= 500 THEN '$500-$1999'
        WHEN total_lifetime_value >= 100 THEN '$100-$499'
        ELSE '$0-$99'
    END
ORDER BY MIN(total_lifetime_value) DESC;
