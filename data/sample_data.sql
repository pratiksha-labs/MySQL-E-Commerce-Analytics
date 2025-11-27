-- Sample Data for E-Commerce Analytics Database - MySQL Version
-- MySQL 8.0+

USE ecommerce_analytics;

-- Disable foreign key checks temporarily
SET FOREIGN_KEY_CHECKS = 0;

-- Clear existing data
TRUNCATE TABLE audit_log;
TRUNCATE TABLE fraud_logs;
TRUNCATE TABLE reviews;
TRUNCATE TABLE payments;
TRUNCATE TABLE inventory;
TRUNCATE TABLE order_details;
TRUNCATE TABLE orders;
TRUNCATE TABLE products;
TRUNCATE TABLE customers;

-- Re-enable foreign key checks
SET FOREIGN_KEY_CHECKS = 1;

-- ============================================
-- INSERT SAMPLE CUSTOMERS
-- ============================================

INSERT INTO customers (customer_email, customer_name, registration_date, customer_segment, is_active) VALUES
('john.doe@email.com', 'John Doe', DATE_SUB(CURDATE(), INTERVAL 365 DAY), 'HIGH_VALUE', 1),
('jane.smith@email.com', 'Jane Smith', DATE_SUB(CURDATE(), INTERVAL 300 DAY), 'VIP', 1),
('bob.johnson@email.com', 'Bob Johnson', DATE_SUB(CURDATE(), INTERVAL 200 DAY), 'MEDIUM_VALUE', 1),
('alice.williams@email.com', 'Alice Williams', DATE_SUB(CURDATE(), INTERVAL 150 DAY), 'HIGH_VALUE', 1),
('charlie.brown@email.com', 'Charlie Brown', DATE_SUB(CURDATE(), INTERVAL 100 DAY), 'LOW_VALUE', 1),
('diana.prince@email.com', 'Diana Prince', DATE_SUB(CURDATE(), INTERVAL 90 DAY), 'MEDIUM_VALUE', 1),
('eve.davis@email.com', 'Eve Davis', DATE_SUB(CURDATE(), INTERVAL 60 DAY), 'NEW', 1),
('frank.miller@email.com', 'Frank Miller', DATE_SUB(CURDATE(), INTERVAL 45 DAY), 'NEW', 1),
('grace.lee@email.com', 'Grace Lee', DATE_SUB(CURDATE(), INTERVAL 30 DAY), 'NEW', 1),
('henry.wilson@email.com', 'Henry Wilson', DATE_SUB(CURDATE(), INTERVAL 15 DAY), 'NEW', 1);

-- ============================================
-- INSERT SAMPLE PRODUCTS
-- ============================================

INSERT INTO products (product_name, category, subcategory, unit_price, cost_price, is_active) VALUES
('Laptop Pro 15"', 'Electronics', 'Computers', 1299.99, 800.00, 1),
('Wireless Mouse', 'Electronics', 'Accessories', 29.99, 15.00, 1),
('USB-C Cable', 'Electronics', 'Accessories', 19.99, 8.00, 1),
('Office Chair', 'Furniture', 'Seating', 249.99, 150.00, 1),
('Standing Desk', 'Furniture', 'Desks', 599.99, 350.00, 1),
('LED Monitor 27"', 'Electronics', 'Displays', 349.99, 200.00, 1),
('Mechanical Keyboard', 'Electronics', 'Accessories', 129.99, 70.00, 1),
('Desk Lamp', 'Furniture', 'Lighting', 49.99, 25.00, 1),
('Notebook Set', 'Office Supplies', 'Stationery', 14.99, 5.00, 1),
('Pen Pack', 'Office Supplies', 'Stationery', 9.99, 3.00, 1);

-- ============================================
-- INSERT SAMPLE INVENTORY
-- ============================================

INSERT INTO inventory (product_id, product_name, current_stock, reorder_point, max_stock, last_restock_date)
SELECT 
    product_id,
    product_name,
    FLOOR(20 + RAND() * 80),
    15,
    150,
    DATE_SUB(CURDATE(), INTERVAL 30 DAY)
FROM products;

-- ============================================
-- INSERT SAMPLE ORDERS
-- ============================================

-- Generate orders for the past 90 days
INSERT INTO orders (customer_id, order_date, order_status, total_amount, payment_method, shipping_cost)
SELECT 
    c.customer_id,
    DATE_SUB(NOW(), INTERVAL FLOOR(RAND() * 90) DAY),
    IF(RAND() < 0.9, 'COMPLETED', 'PENDING'),
    0, -- Will be updated after order details
    CASE 
        WHEN RAND() < 0.5 THEN 'credit_card'
        WHEN RAND() < 0.8 THEN 'paypal'
        ELSE 'bank_transfer'
    END,
    ROUND(5 + RAND() * 20, 2)
FROM customers c
CROSS JOIN (SELECT 1 UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 UNION SELECT 5) AS numbers
LIMIT 100;

-- ============================================
-- INSERT SAMPLE ORDER DETAILS
-- ============================================

INSERT INTO order_details (order_id, product_id, quantity, unit_price)
SELECT 
    o.order_id,
    p.product_id,
    FLOOR(1 + RAND() * 3),
    p.unit_price
FROM orders o
CROSS JOIN products p
WHERE RAND() < 0.3
LIMIT 300;

-- ============================================
-- UPDATE ORDER TOTALS
-- ============================================

UPDATE orders o
SET total_amount = (
    SELECT COALESCE(SUM(line_total), 0)
    FROM order_details od
    WHERE od.order_id = o.order_id
);

-- ============================================
-- INSERT SAMPLE PAYMENTS
-- ============================================

INSERT INTO payments (order_id, payment_method, payment_status, amount, transaction_id)
SELECT 
    order_id,
    payment_method,
    IF(order_status = 'COMPLETED', 'COMPLETED', 'PENDING'),
    total_amount,
    CONCAT('TXN-', order_id, '-', FLOOR(RAND() * 100000))
FROM orders;

-- ============================================
-- INSERT SAMPLE REVIEWS
-- ============================================

INSERT INTO reviews (product_id, customer_id, order_id, rating, review_text, is_verified_purchase)
SELECT 
    od.product_id,
    o.customer_id,
    o.order_id,
    FLOOR(3 + RAND() * 3), -- Ratings between 3-5
    CASE 
        WHEN RAND() < 0.5 THEN 'Great product, highly recommended!'
        WHEN RAND() < 0.7 THEN 'Good quality, fast shipping.'
        ELSE 'Satisfied with the purchase.'
    END,
    1
FROM orders o
JOIN order_details od ON o.order_id = od.order_id
WHERE o.order_status = 'COMPLETED'
    AND RAND() < 0.3
LIMIT 50;

-- ============================================
-- UPDATE CUSTOMER LAST PURCHASE DATE
-- ============================================

UPDATE customers c
SET last_purchase_date = (
    SELECT MAX(order_date)
    FROM orders o
    WHERE o.customer_id = c.customer_id
        AND o.order_status = 'COMPLETED'
);

-- ============================================
-- CALCULATE AND UPDATE CUSTOMER LTV
-- ============================================

CALL update_all_customer_ltv();

-- ============================================
-- UPDATE CUSTOMER SEGMENTS
-- ============================================

CALL update_customer_segments();

-- ============================================
-- DISPLAY SUMMARY
-- ============================================

SELECT 'Sample data loaded successfully!' as message;
SELECT COUNT(*) as total_customers FROM customers;
SELECT COUNT(*) as total_products FROM products;
SELECT COUNT(*) as total_orders FROM orders;
SELECT COUNT(*) as total_order_details FROM order_details;
