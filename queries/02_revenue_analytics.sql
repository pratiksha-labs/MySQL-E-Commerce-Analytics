-- Revenue Analytics Queries - MySQL Version
-- MySQL 8.0+

USE ecommerce_analytics;

-- ============================================
-- QUERY 1: Daily Revenue Trend (Last 30 Days)
-- ============================================

SELECT 
    DATE(order_date) as order_day,
    COUNT(*) as total_orders,
    COUNT(DISTINCT customer_id) as unique_customers,
    SUM(total_amount) as daily_revenue,
    AVG(total_amount) as avg_order_value,
    AVG(SUM(total_amount)) OVER (
        ORDER BY DATE(order_date)
        ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    ) as moving_avg_7d
FROM orders
WHERE order_status = 'COMPLETED'
    AND order_date >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
GROUP BY DATE(order_date)
ORDER BY order_day;

-- ============================================
-- QUERY 2: Revenue by Payment Method
-- ============================================

SELECT 
    payment_method,
    COUNT(*) as transaction_count,
    SUM(total_amount) as total_revenue,
    AVG(total_amount) as avg_transaction_value,
    ROUND(SUM(total_amount) / (SELECT SUM(total_amount) FROM orders WHERE order_status = 'COMPLETED') * 100, 2) as revenue_share_pct
FROM orders
WHERE order_status = 'COMPLETED'
    AND order_date >= DATE_SUB(CURDATE(), INTERVAL 90 DAY)
GROUP BY payment_method
ORDER BY total_revenue DESC;

-- ============================================
-- QUERY 3: Monthly Revenue Comparison
-- ============================================

SELECT 
    DATE_FORMAT(order_date, '%Y-%m') as month,
    COUNT(*) as total_orders,
    SUM(total_amount) as monthly_revenue,
    AVG(total_amount) as avg_order_value,
    LAG(SUM(total_amount)) OVER (ORDER BY DATE_FORMAT(order_date, '%Y-%m')) as prev_month_revenue,
    ROUND(
        (SUM(total_amount) - LAG(SUM(total_amount)) OVER (ORDER BY DATE_FORMAT(order_date, '%Y-%m'))) /
        NULLIF(LAG(SUM(total_amount)) OVER (ORDER BY DATE_FORMAT(order_date, '%Y-%m')), 0) * 100,
        2
    ) as growth_percentage
FROM orders
WHERE order_status = 'COMPLETED'
    AND order_date >= DATE_SUB(CURDATE(), INTERVAL 12 MONTH)
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY month DESC;

-- ============================================
-- QUERY 4: Revenue by Category
-- ============================================

SELECT 
    p.category,
    COUNT(DISTINCT o.order_id) as order_count,
    SUM(od.line_total) as category_revenue,
    ROUND(AVG(od.line_total), 2) as avg_line_value,
    ROUND(
        SUM(od.line_total) / (
            SELECT SUM(total_amount) 
            FROM orders 
            WHERE order_status = 'COMPLETED'
                AND order_date >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
        ) * 100, 
        2
    ) as revenue_share_pct
FROM products p
JOIN order_details od ON p.product_id = od.product_id
JOIN orders o ON od.order_id = o.order_id
WHERE o.order_status = 'COMPLETED'
    AND o.order_date >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
GROUP BY p.category
ORDER BY category_revenue DESC;
