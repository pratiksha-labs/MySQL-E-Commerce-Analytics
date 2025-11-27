-- Complete Setup Script for E-Commerce Analytics Database - MySQL Version
-- Run this file to set up the entire database system
-- MySQL 8.0+

SELECT 'Starting E-Commerce Analytics Database Setup (MySQL Version)...' as message;
SELECT '' as message;

-- Step 1: Create Schema and Tables
SELECT 'Step 1: Creating schema and tables...' as message;
SOURCE schema/01_schema.sql;
SELECT 'Schema created successfully!' as message;
SELECT '' as message;

-- Step 2: Create Functions
SELECT 'Step 2: Creating stored functions and procedures...' as message;
SOURCE functions/01_customer_ltv.sql;
SELECT 'Functions created successfully!' as message;
SELECT '' as message;

-- Step 3: Create Triggers
SELECT 'Step 3: Creating triggers...' as message;
SOURCE triggers/01_fraud_detection.sql;
SELECT 'Triggers created successfully!' as message;
SELECT '' as message;

-- Step 4: Create Views
SELECT 'Step 4: Creating analytics views...' as message;
SOURCE views/01_analytics_views.sql;
SELECT 'Views created successfully!' as message;
SELECT '' as message;

-- Step 5: Load Sample Data
SELECT 'Step 5: Loading sample data...' as message;
SOURCE data/sample_data.sql;
SELECT 'Sample data loaded successfully!' as message;
SELECT '' as message;

SELECT '=========================================' as message;
SELECT 'E-Commerce Analytics Database Setup Complete!' as message;
SELECT '=========================================' as message;
SELECT '' as message;
SELECT 'Next steps:' as message;
SELECT '1. Run sample queries from queries/ directory' as message;
SELECT '2. Update customer LTV: CALL update_all_customer_ltv();' as message;
SELECT '3. Update segments: CALL update_customer_segments();' as message;
SELECT '' as message;
