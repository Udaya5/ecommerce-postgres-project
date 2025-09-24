-- 02_generate_synthetic_data.sql
-- Generate synthetic data for customers, products, orders

-- Customers: 1,000
INSERT INTO raw.customers (first_name, last_name, email)
SELECT
    'First' || gs AS first_name,
    'Last' || gs AS last_name,
    'customer' || gs || '@mail.com' AS email
FROM generate_series(1,1000) AS gs;

-- Products: 100
INSERT INTO raw.products (product_name, category, price)
SELECT
    'Product' || gs AS product_name,
    CASE WHEN gs % 3 = 0 THEN 'Electronics'
         WHEN gs % 3 = 1 THEN 'Clothing'
         ELSE 'Home' END AS category,
    round(random()*100+1,2) AS price
FROM generate_series(1,100) AS gs;

-- Orders: 50,000
INSERT INTO raw.orders (customer_id, product_id, quantity, order_date)
SELECT
    (1 + floor(random()*1000))::int AS customer_id,
    (1 + floor(random()*100))::int AS product_id,
    (1 + floor(random()*5))::int AS quantity,
    date '2023-01-01' + (floor(random()*365))::int AS order_date
FROM generate_series(1,50000) AS gs;
