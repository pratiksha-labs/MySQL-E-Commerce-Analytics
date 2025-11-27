-- Fraud Detection Triggers - MySQL Version
-- MySQL 8.0+

USE ecommerce_analytics;

DELIMITER $$

-- ============================================
-- FRAUD DETECTION TRIGGER
-- Note: MySQL triggers are more limited than PostgreSQL
-- We'll use a simpler approach
-- ============================================

DROP TRIGGER IF EXISTS fraud_detection_trigger$$

CREATE TRIGGER fraud_detection_trigger
BEFORE INSERT ON orders
FOR EACH ROW
BEGIN
    DECLARE customer_orders_count INT DEFAULT 0;
    DECLARE avg_order_amount DECIMAL(10,2) DEFAULT 0;
    DECLARE customer_age_days INT DEFAULT 0;
    DECLARE fraud_score INT DEFAULT 0;
    DECLARE detected_rules_text TEXT DEFAULT '';
    
    -- Rule 1: Multiple orders in short time window (1 hour)
    SELECT COUNT(*) INTO customer_orders_count
    FROM orders 
    WHERE customer_id = NEW.customer_id 
        AND order_date >= DATE_SUB(NEW.order_date, INTERVAL 1 HOUR);
    
    IF customer_orders_count >= 3 THEN
        SET fraud_score = fraud_score + 30;
        SET detected_rules_text = CONCAT(detected_rules_text, 'MULTIPLE_ORDERS_SHORT_TIME,');
    END IF;
    
    -- Rule 2: Unusually large order amount (5x average)
    SELECT AVG(total_amount) INTO avg_order_amount
    FROM orders 
    WHERE customer_id = NEW.customer_id
        AND order_status = 'COMPLETED';
    
    IF avg_order_amount IS NOT NULL AND NEW.total_amount > avg_order_amount * 5 THEN
        SET fraud_score = fraud_score + 40;
        SET detected_rules_text = CONCAT(detected_rules_text, 'LARGE_ORDER_ANOMALY,');
    END IF;
    
    -- Rule 3: New customer with high-value order
    SELECT DATEDIFF(NEW.order_date, registration_date) INTO customer_age_days
    FROM customers 
    WHERE customer_id = NEW.customer_id;
    
    IF customer_age_days <= 7 AND NEW.total_amount > 500 THEN
        SET fraud_score = fraud_score + 25;
        SET detected_rules_text = CONCAT(detected_rules_text, 'NEW_CUSTOMER_HIGH_VALUE,');
    END IF;
    
    -- Rule 4: High-value credit card transaction
    IF NEW.payment_method = 'credit_card' AND NEW.total_amount > 1000 THEN
        SET fraud_score = fraud_score + 15;
        SET detected_rules_text = CONCAT(detected_rules_text, 'HIGH_VALUE_CREDIT_CARD,');
    END IF;
    
    -- Rule 5: First order with very high value
    IF NOT EXISTS (
        SELECT 1 FROM orders 
        WHERE customer_id = NEW.customer_id
    ) AND NEW.total_amount > 300 THEN
        SET fraud_score = fraud_score + 20;
        SET detected_rules_text = CONCAT(detected_rules_text, 'FIRST_ORDER_HIGH_VALUE,');
    END IF;
    
    -- Log potential fraud if score exceeds threshold
    IF fraud_score >= 50 THEN
        -- Flag order for review
        SET NEW.order_status = 'UNDER_REVIEW';
        
        -- Note: We'll insert into fraud_logs after the order is created
        -- This will be done via an AFTER INSERT trigger
    END IF;
    
    -- Store fraud score in a session variable for the AFTER trigger
    SET @last_fraud_score = fraud_score;
    SET @last_detected_rules = TRIM(TRAILING ',' FROM detected_rules_text);
END$$

-- ============================================
-- AFTER INSERT TRIGGER TO LOG FRAUD
-- ============================================

DROP TRIGGER IF EXISTS fraud_log_trigger$$

CREATE TRIGGER fraud_log_trigger
AFTER INSERT ON orders
FOR EACH ROW
BEGIN
    IF @last_fraud_score >= 50 THEN
        INSERT INTO fraud_logs (
            order_id, 
            customer_id, 
            fraud_score, 
            detected_rules, 
            review_status
        ) VALUES (
            NEW.order_id, 
            NEW.customer_id, 
            @last_fraud_score, 
            @last_detected_rules,
            'PENDING_REVIEW'
        );
    END IF;
    
    -- Reset session variables
    SET @last_fraud_score = 0;
    SET @last_detected_rules = '';
END$$

DELIMITER ;
