-- 04_indexes_materialized_views_and_analytics.sql
-- Add indexes, materialized views, and run analytics queries

-- Indexes for performance
CREATE INDEX IF NOT EXISTS idx_fact_orders_customer ON warehouse.fact_orders(customer_sk);
CREATE INDEX IF NOT EXISTS idx_fact_orders_product ON warehouse.fact_orders(product_sk);
CREATE INDEX IF NOT EXISTS idx_fact_orders_date ON warehouse.fact_orders(date_sk);

-- Materialized view: daily revenue
CREATE MATERIALIZED VIEW IF NOT EXISTS warehouse.mv_daily_revenue AS
SELECT
    d.order_date,
    SUM(f.quantity * p.price) AS total_revenue
FROM warehouse.fact_orders f
JOIN warehouse.dim_date d ON f.date_sk = d.date_sk
JOIN warehouse.dim_products p ON f.product_sk = p.product_sk
GROUP BY d.order_date;

-- Analytics queries
-- Top 5 customers by total orders
SELECT c.first_name, c.last_name, SUM(f.quantity) AS total_orders
FROM warehouse.fact_orders f
JOIN warehouse.dim_customers c ON f.customer_sk = c.customer_sk
GROUP BY c.first_name, c.last_name
ORDER BY total_orders DESC
LIMIT 5;

-- Top 5 products by quantity sold
SELECT p.product_name, SUM(f.quantity) AS total_sold
FROM warehouse.fact_orders f
JOIN warehouse.dim_products p ON f.product_sk = p.product_sk
GROUP BY p.product_name
ORDER BY total_sold DESC
LIMIT 5;

-- Total revenue per day
SELECT * FROM warehouse.mv_daily_revenue
ORDER BY order_date
LIMIT 10;
