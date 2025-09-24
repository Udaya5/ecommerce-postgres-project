-- 03_etl_build_star_schema.sql
-- ETL to build star schema: dimensions + fact table

-- Dim Customers
CREATE TABLE IF NOT EXISTS warehouse.dim_customers (
    customer_sk SERIAL PRIMARY KEY,
    customer_id INT UNIQUE,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    email VARCHAR(100)
);

INSERT INTO warehouse.dim_customers (customer_id, first_name, last_name, email)
SELECT customer_id, first_name, last_name, email
FROM raw.customers
ON CONFLICT (customer_id) DO NOTHING;

-- Dim Products
CREATE TABLE IF NOT EXISTS warehouse.dim_products (
    product_sk SERIAL PRIMARY KEY,
    product_id INT UNIQUE,
    product_name VARCHAR(100),
    category VARCHAR(50),
    price NUMERIC(10,2)
);

INSERT INTO warehouse.dim_products (product_id, product_name, category, price)
SELECT product_id, product_name, category, price
FROM raw.products
ON CONFLICT (product_id) DO NOTHING;

-- Dim Date
CREATE TABLE IF NOT EXISTS warehouse.dim_date (
    date_sk SERIAL PRIMARY KEY,
    order_date DATE UNIQUE,
    year INT,
    month INT,
    day INT
);

INSERT INTO warehouse.dim_date (order_date, year, month, day)
SELECT DISTINCT
    order_date,
    EXTRACT(YEAR FROM order_date)::int,
    EXTRACT(MONTH FROM order_date)::int,
    EXTRACT(DAY FROM order_date)::int
FROM raw.orders
ON CONFLICT (order_date) DO NOTHING;

-- Fact Orders
CREATE TABLE IF NOT EXISTS warehouse.fact_orders (
    order_sk SERIAL PRIMARY KEY,
    customer_sk INT REFERENCES warehouse.dim_customers(customer_sk),
    product_sk INT REFERENCES warehouse.dim_products(product_sk),
    date_sk INT REFERENCES warehouse.dim_date(date_sk),
    quantity INT
);

INSERT INTO warehouse.fact_orders (customer_sk, product_sk, date_sk, quantity)
SELECT
    c.customer_sk,
    p.product_sk,
    d.date_sk,
    o.quantity
FROM raw.orders o
JOIN warehouse.dim_customers c ON o.customer_id = c.customer_id
JOIN warehouse.dim_products p ON o.product_id = p.product_id
JOIN warehouse.dim_date d ON o.order_date = d.order_date;
