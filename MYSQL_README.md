-- E-Commerce Analytics Database - MySQL Version

## ⚠️ Important Notes

This is a **simplified MySQL version** of the E-Commerce Analytics Database. Some features from the PostgreSQL version are not available or have been simplified.

## 🔧 Requirements

- **MySQL 8.0 or higher** (required for window functions and CTEs)
- MySQL Workbench or command-line client
- Windows, Linux, or macOS

## 📦 What's Included

### ✅ Available Features
- 8 tables with sample data
- 2 stored functions (LTV calculation, segmentation)
- 2 stored procedures (batch updates)
- 2 triggers (fraud detection - simplified)
- 5+ analytics views
- 20+ sample queries
- Indexes for performance

### ❌ Not Available (PostgreSQL-only features)
- Materialized views (use regular tables with manual refresh)
- Advanced trigger capabilities
- Some complex window functions
- CONCURRENTLY index creation
- Schemas (MySQL uses databases instead)
- Some PostgreSQL-specific syntax

## 🚀 Quick Start

### Method 1: Using MySQL Workbench (GUI)

1. **Open MySQL Workbench**
2. **Connect to your MySQL server**
3. **Run setup script**:
   - File → Open SQL Script
   - Select `mysql/setup.sql`
   - Click Execute (⚡ lightning bolt icon)
4. **Wait for completion** (30-60 seconds)
5. **Verify**: Run `SELECT * FROM customers LIMIT 5;`

### Method 2: Using Command Line

```bash
# Navigate to mysql directory
cd mysql

# Run setup (you'll be prompted for password)
mysql -u root -p < setup.sql

# Or run interactively
mysql -u root -p
source setup.sql
```

### Method 3: Step-by-Step

```bash
cd mysql

# Create database and tables
mysql -u root -p < schema/01_schema.sql

# Create functions
mysql -u root -p < functions/01_customer_ltv.sql

# Create triggers
mysql -u root -p < triggers/01_fraud_detection.sql

# Create views
mysql -u root -p < views/01_analytics_views.sql

# Load sample data
mysql -u root -p < data/sample_data.sql
```

## 📊 Using the Database

### Connect to Database

```bash
mysql -u root -p ecommerce_analytics
```

### Run Sample Queries

```sql
-- Top customers
SELECT * FROM customers 
ORDER BY total_lifetime_value DESC 
LIMIT 10;

-- Revenue trend
SELECT * FROM monthly_revenue_analysis;

-- Product performance
SELECT * FROM product_performance 
ORDER BY total_revenue DESC;
```

### Update Customer Metrics

```sql
-- Update all customer LTV
CALL update_all_customer_ltv();

-- Update customer segments
CALL update_customer_segments();
```

## 🔍 Key Differences from PostgreSQL Version

### 1. No Materialized Views
PostgreSQL has materialized views, MySQL doesn't. 

**Workaround**: Create regular tables and refresh manually:
```sql
-- Create a "materialized" table
CREATE TABLE customer_dashboard_cache AS
SELECT 
    c.customer_id,
    c.customer_name,
    c.total_lifetime_value,
    COUNT(o.order_id) as total_orders
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name, c.total_lifetime_value;

-- Refresh it manually
TRUNCATE customer_dashboard_cache;
INSERT INTO customer_dashboard_cache
SELECT ... -- same query as above
```

### 2. Simpler Triggers
MySQL triggers are more limited. The fraud detection is simplified.

### 3. Different Syntax
- `SERIAL` → `INT AUTO_INCREMENT`
- `BOOLEAN` → `TINYINT(1)`
- `CURRENT_TIMESTAMP` → `NOW()` or `CURDATE()`
- Schema → Database

### 4. No CONCURRENTLY
MySQL doesn't support `CREATE INDEX CONCURRENTLY`. Indexes are created normally.

## 📁 Project Structure

```
mysql/
├── schema/
│   └── 01_schema.sql           # Tables and indexes
├── functions/
│   └── 01_customer_ltv.sql     # Functions and procedures
├── triggers/
│   └── 01_fraud_detection.sql  # Triggers
├── views/
│   └── 01_analytics_views.sql  # Views
├── queries/
│   ├── 01_customer_analytics.sql
│   └── 02_revenue_analytics.sql
├── data/
│   └── sample_data.sql         # Sample data
└── setup.sql                   # Complete setup
```

## 🎯 Sample Queries

### Customer Analytics
```bash
mysql -u root -p ecommerce_analytics < queries/01_customer_analytics.sql
```

### Revenue Analytics
```bash
mysql -u root -p ecommerce_analytics < queries/02_revenue_analytics.sql
```

## 🆘 Troubleshooting

### "Access denied for user"
**Solution**: Check your MySQL username and password

### "Unknown database"
**Solution**: Run the schema creation first: `mysql -u root -p < schema/01_schema.sql`

### "This function has none of DETERMINISTIC..."
**Solution**: Add to my.cnf:
```
[mysqld]
log_bin_trust_function_creators=1
```

Or run:
```sql
SET GLOBAL log_bin_trust_function_creators = 1;
```

### "Window function not supported"
**Solution**: Upgrade to MySQL 8.0 or higher

## 📚 Documentation

For general documentation, see the main project files:
- `../README.md` - Project overview
- `../GETTING_STARTED.md` - Getting started guide
- `../EXAMPLES.md` - Usage examples

## ⚡ Performance Tips

1. **Add indexes** for your specific queries
2. **Use EXPLAIN** to analyze query performance
3. **Optimize queries** - avoid SELECT *
4. **Regular maintenance**:
   ```sql
   OPTIMIZE TABLE customers;
   ANALYZE TABLE orders;
   ```

## 🔄 Maintenance

### Daily Tasks
```sql
CALL update_all_customer_ltv();
CALL update_customer_segments();
```

### Weekly Tasks
```sql
OPTIMIZE TABLE customers;
OPTIMIZE TABLE orders;
ANALYZE TABLE customers;
ANALYZE TABLE orders;
```

## 💡 Tips

1. **Use MySQL Workbench** for easier management
2. **Enable query logging** for debugging
3. **Regular backups**:
   ```bash
   mysqldump -u root -p ecommerce_analytics > backup.sql
   ```
4. **Monitor performance**:
   ```sql
   SHOW PROCESSLIST;
   SHOW STATUS LIKE 'Threads_connected';
   ```

## 🎓 Learning Resources

- MySQL 8.0 Window Functions: https://dev.mysql.com/doc/refman/8.0/en/window-functions.html
- MySQL CTEs: https://dev.mysql.com/doc/refman/8.0/en/with.html
- MySQL Stored Procedures: https://dev.mysql.com/doc/refman/8.0/en/stored-programs.html

## ⚖️ PostgreSQL vs MySQL

If you need the full feature set, consider using PostgreSQL instead:
- Better for analytics workloads
- More advanced SQL features
- Materialized views
- Better window function support
- All features in this project work perfectly

---

**Version**: 1.0 (MySQL)  
**MySQL Version**: 8.0+  
**Status**: Simplified version - some features limited
