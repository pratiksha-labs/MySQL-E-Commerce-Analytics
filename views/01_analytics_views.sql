-- Analytics Views - MySQL Version
-- MySQL 8.0+

USE ecommerce_analytics;

-- ============================================
-- TOP SELLING PRODUCTS VIEW
-- ============================================

CREATE OR REPLACE VIEW top_selling_products AS
SELECT 
    p.product_id,
    p.product_name,
    p.category,
    p.subcategory,
    SUM(od.quantity) as total_units_sold,
    SUM(od.line_total) as total_revenue,
    COUNT(DISTINCT od.order_id) as total_orders,
    AVG(od.unit_price) as avg_selling_price,
    RANK() OVER (ORDER BY SUM(od.quantity) DESC) as sales_rank,
    PERCENT_RANK() OVER (ORDER BY SUM(od.quantity) DESC) as percentile_rank,
    RANK() OVER (PARTITION BY p.category ORDER BY SUM(od.quantity) DESC) as category_rank
FROM products p
JOIN order_details od ON p.product_id = od.product_id
JOIN orders o ON od.order_id = o.order_id
WHERE o.order_status = 'COMPLETED'
    AND o.order_date >= DATE_SUB(CURDATE(), INTERVAL 90 DAY)
GROUP BY p.product_id, p.product_name, p.category, p.subcategory;

-- ============================================
-- MONTHLY REVENUE ANALYSIS VIEW
-- ============================================

CREATE OR REPLACE VIEW monthly_revenue_analysis AS
WITH monthly_revenue AS (
    SELECT 
        DATE_FORMAT(order_date, '%Y-%m-01') as month,
        SUM(total_amount) as monthly_revenue,
        COUNT(*) as total_orders,
        COUNT(DISTINCT customer_id) as unique_customers,
        AVG(total_amount) as avg_order_value
    FROM orders
    WHERE order_status = 'COMPLETED'
        AND order_date >= DATE_SUB(CURDATE(), INTERVAL 12 MONTH)
    GROUP BY DATE_FORMAT(order_date, '%Y-%m-01')
)
SELECT 
    month,
    monthly_revenue,
    total_orders,
    unique_customers,
    avg_order_value,
    LAG(monthly_revenue, 1) OVER (ORDER BY month) as prev_month_revenue,
    CASE 
        WHEN LAG(monthly_revenue, 1) OVER (ORDER BY month) IS NOT NULL
        THEN ROUND(((monthly_revenue - LAG(monthly_revenue, 1) OVER (ORDER BY month)) / 
                   LAG(monthly_revenue, 1) OVER (ORDER BY month)) * 100, 2)
        ELSE 0
    END as growth_percentage,
    SUM(monthly_revenue) OVER (ORDER BY month ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) as cumulative_revenue
FROM monthly_revenue
ORDER BY month;

-- ============================================
-- PRODUCT PERFORMANCE VIEW
-- ============================================

CREATE OR REPLACE VIEW product_performance AS
SELECT 
    p.product_id,
    p.product_name,
    p.category,
    p.unit_price,
    p.cost_price,
    COALESCE(SUM(od.quantity), 0) as total_sold,
    COALESCE(SUM(od.line_total), 0) as total_revenue,
    COALESCE(SUM(od.line_total) - SUM(od.quantity * p.cost_price), 0) as total_profit,
    CASE 
        WHEN SUM(od.line_total) > 0 
        THEN ROUND((SUM(od.line_total) - SUM(od.quantity * p.cost_price)) / SUM(od.line_total) * 100, 2)
        ELSE 0
    END as profit_margin_pct,
    COALESCE(AVG(r.rating), 0) as avg_rating,
    COUNT(DISTINCT r.review_id) as review_count,
    i.current_stock,
    i.reorder_point
FROM products p
LEFT JOIN order_details od ON p.product_id = od.product_id
LEFT JOIN orders o ON od.order_id = o.order_id AND o.order_status = 'COMPLETED'
LEFT JOIN reviews r ON p.product_id = r.product_id
LEFT JOIN inventory i ON p.product_id = i.product_id
WHERE p.is_active = 1
GROUP BY p.product_id, p.product_name, p.category, p.unit_price, p.cost_price, 
         i.current_stock, i.reorder_point;

-- ============================================
-- CUSTOMER SEGMENTATION VIEW
-- ============================================

CREATE OR REPLACE VIEW customer_segmentation AS
SELECT 
    c.customer_id,
    c.customer_name,
    c.customer_email,
    c.customer_segment,
    c.total_lifetime_value,
    c.registration_date,
    c.last_purchase_date,
    COUNT(o.order_id) as total_orders,
    COALESCE(SUM(o.total_amount), 0) as total_spent,
    COALESCE(AVG(o.total_amount), 0) as avg_order_value,
    DATEDIFF(CURDATE(), c.last_purchase_date) as days_since_last_purchase,
    CASE 
        WHEN c.last_purchase_date >= DATE_SUB(CURDATE(), INTERVAL 30 DAY) THEN 'ACTIVE'
        WHEN c.last_purchase_date >= DATE_SUB(CURDATE(), INTERVAL 90 DAY) THEN 'AT_RISK'
        WHEN c.last_purchase_date >= DATE_SUB(CURDATE(), INTERVAL 180 DAY) THEN 'DORMANT'
        ELSE 'CHURNED'
    END as activity_status,
    NTILE(4) OVER (ORDER BY c.total_lifetime_value DESC) as value_quartile
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id AND o.order_status = 'COMPLETED'
WHERE c.is_active = 1
GROUP BY c.customer_id, c.customer_name, c.customer_email, c.customer_segment, 
         c.total_lifetime_value, c.registration_date, c.last_purchase_date;

-- ============================================
-- EXECUTIVE SUMMARY VIEW
-- ============================================

CREATE OR REPLACE VIEW executive_summary AS
SELECT 
    DATE_FORMAT(order_date, '%Y-%m-01') as month,
    COUNT(DISTINCT customer_id) as unique_customers,
    COUNT(*) as total_orders,
    SUM(total_amount) as total_revenue,
    AVG(total_amount) as avg_order_value,
    SUM(shipping_cost) as total_shipping_revenue,
    SUM(CASE WHEN order_date >= DATE_FORMAT(CURDATE(), '%Y-%m-01') 
        THEN total_amount ELSE 0 END) as current_month_revenue,
    SUM(CASE WHEN order_date >= DATE_SUB(DATE_FORMAT(CURDATE(), '%Y-%m-01'), INTERVAL 1 MONTH)
              AND order_date < DATE_FORMAT(CURDATE(), '%Y-%m-01')
        THEN total_amount ELSE 0 END) as prev_month_revenue
FROM orders
WHERE order_status = 'COMPLETED'
    AND order_date >= DATE_SUB(CURDATE(), INTERVAL 12 MONTH)
GROUP BY DATE_FORMAT(order_date, '%Y-%m-01')
ORDER BY month DESC;
