-- Customer Lifetime Value Functions - MySQL Version
-- MySQL 8.0+

USE ecommerce_analytics;

DELIMITER $$

-- ============================================
-- CUSTOMER LIFETIME VALUE CALCULATION
-- ============================================

DROP FUNCTION IF EXISTS calculate_customer_ltv$$

CREATE FUNCTION calculate_customer_ltv(customer_id_param INT)
RETURNS DECIMAL(10,2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE ltv DECIMAL(10,2);
    DECLARE avg_order_value DECIMAL(8,2);
    DECLARE purchase_frequency DECIMAL(4,2);
    DECLARE total_orders INT;
    DECLARE date_diff_days INT;
    
    -- Calculate metrics
    SELECT 
        AVG(total_amount),
        COUNT(*),
        DATEDIFF(MAX(order_date), MIN(order_date))
    INTO avg_order_value, total_orders, date_diff_days
    FROM orders 
    WHERE customer_id = customer_id_param 
        AND order_status = 'COMPLETED'
        AND order_date >= DATE_SUB(CURDATE(), INTERVAL 2 YEAR);
    
    -- If no orders found, return 0
    IF total_orders = 0 OR avg_order_value IS NULL THEN
        RETURN 0;
    END IF;
    
    -- Calculate purchase frequency (orders per year)
    IF date_diff_days > 0 THEN
        SET purchase_frequency = total_orders / (date_diff_days / 365.0);
    ELSE
        SET purchase_frequency = total_orders;
    END IF;
    
    -- LTV Formula: Average Order Value × Purchase Frequency × 2.5 years
    SET ltv = avg_order_value * purchase_frequency * 2.5;
    
    RETURN IFNULL(ltv, 0);
END$$

-- ============================================
-- CUSTOMER SEGMENTATION FUNCTION
-- ============================================

DROP FUNCTION IF EXISTS assign_customer_segment$$

CREATE FUNCTION assign_customer_segment(customer_id_param INT)
RETURNS VARCHAR(50)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE ltv_value DECIMAL(10,2);
    DECLARE order_count INT;
    DECLARE last_order_date TIMESTAMP;
    DECLARE segment VARCHAR(50);
    DECLARE days_since_order INT;
    
    -- Get customer metrics
    SELECT 
        c.total_lifetime_value,
        COUNT(o.order_id),
        MAX(o.order_date)
    INTO ltv_value, order_count, last_order_date
    FROM customers c
    LEFT JOIN orders o ON c.customer_id = o.customer_id
    WHERE c.customer_id = customer_id_param
    GROUP BY c.customer_id, c.total_lifetime_value;
    
    -- Calculate days since last order
    IF last_order_date IS NOT NULL THEN
        SET days_since_order = DATEDIFF(CURDATE(), last_order_date);
    ELSE
        SET days_since_order = 9999;
    END IF;
    
    -- Segment logic
    IF order_count = 0 THEN
        SET segment = 'NEW';
    ELSEIF days_since_order > 180 THEN
        SET segment = 'CHURNED';
    ELSEIF ltv_value >= 5000 THEN
        SET segment = 'VIP';
    ELSEIF ltv_value >= 2000 THEN
        SET segment = 'HIGH_VALUE';
    ELSEIF ltv_value >= 500 THEN
        SET segment = 'MEDIUM_VALUE';
    ELSE
        SET segment = 'LOW_VALUE';
    END IF;
    
    RETURN segment;
END$$

DELIMITER ;

-- ============================================
-- STORED PROCEDURES FOR BATCH UPDATES
-- ============================================

DELIMITER $$

DROP PROCEDURE IF EXISTS update_all_customer_ltv$$

CREATE PROCEDURE update_all_customer_ltv()
BEGIN
    DECLARE done INT DEFAULT FALSE;
    DECLARE cust_id INT;
    DECLARE updated_count INT DEFAULT 0;
    
    DECLARE customer_cursor CURSOR FOR 
        SELECT customer_id FROM customers WHERE is_active = 1;
    
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;
    
    OPEN customer_cursor;
    
    read_loop: LOOP
        FETCH customer_cursor INTO cust_id;
        IF done THEN
            LEAVE read_loop;
        END IF;
        
        UPDATE customers
        SET total_lifetime_value = calculate_customer_ltv(cust_id)
        WHERE customer_id = cust_id;
        
        SET updated_count = updated_count + 1;
    END LOOP;
    
    CLOSE customer_cursor;
    
    SELECT updated_count AS customers_updated;
END$$

DROP PROCEDURE IF EXISTS update_customer_segments$$

CREATE PROCEDURE update_customer_segments()
BEGIN
    UPDATE customers
    SET customer_segment = assign_customer_segment(customer_id);
    
    SELECT ROW_COUNT() AS customers_updated;
END$$

DELIMITER ;
