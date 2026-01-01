CREATE DATABASE IF NOT EXISTS ecommerce_bigdata;
USE ecommerce_bigdata;

CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    gender VARCHAR(10),
    age INT,
    email VARCHAR(100),
    phone VARCHAR(15),
    state VARCHAR(50),
    city VARCHAR(50),
    region VARCHAR(20),
    signup_date DATE,
    customer_segment VARCHAR(30),
    total_orders INT DEFAULT 0,
    total_spent DECIMAL(12,2) DEFAULT 0,
    is_active BOOLEAN
);

CREATE TABLE products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(100),
    category VARCHAR(50),
    sub_category VARCHAR(50),
    brand VARCHAR(50),
    price DECIMAL(10,2),
    cost DECIMAL(10,2),
    rating DECIMAL(3,2),
    stock_quantity INT,
    supplier VARCHAR(50),
    launch_date DATE,
    warranty_years INT,
    discount_percent DECIMAL(5,2),
    is_available BOOLEAN
);

CREATE TABLE orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT,
    order_date DATE,
    ship_date DATE,
    order_status VARCHAR(30),
    payment_method VARCHAR(30),
    shipping_mode VARCHAR(30),
    shipping_cost DECIMAL(8,2),
    discount DECIMAL(8,2),
    tax DECIMAL(8,2),
    total_amount DECIMAL(12,2),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE order_items (
    order_item_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT,
    unit_price DECIMAL(10,2),
    total_price DECIMAL(12,2),
    profit DECIMAL(12,2),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

INSERT INTO customers
(first_name,last_name,gender,age,email,phone,state,city,region,signup_date,customer_segment,is_active)
SELECT
    CONCAT('Customer',id),
    CONCAT('User',id),
    IF(id%2=0,'Male','Female'),
    20 + (id % 30),
    CONCAT('customer',id,'@gmail.com'),
    CONCAT('98',LPAD(id,8,'0')),
    ELT((id%5)+1,'Maharashtra','Delhi','Karnataka','Gujarat','UP'),
    ELT((id%5)+1,'Mumbai','Delhi','Bangalore','Ahmedabad','Lucknow'),
    ELT((id%4)+1,'West','North','South','East'),
    DATE_ADD('2022-01-01', INTERVAL id DAY),
    ELT((id%3)+1,'Consumer','Corporate','Home Office'),
    1
FROM (
    SELECT @c:=@c+1 id
    FROM information_schema.tables,(SELECT @c:=0) x
    LIMIT 50
) t;

INSERT INTO products
(product_name, category, sub_category, brand, price, cost, rating,
 stock_quantity, supplier, launch_date, warranty_years,
 discount_percent, is_available)
SELECT
    CONCAT('Product-', id),
    ELT((id % 4) + 1, 'Electronics', 'Fashion', 'Home', 'Books'),
    ELT((id % 4) + 1, 'Mobile', 'Clothing', 'Kitchen', 'Education'),
    ELT((id % 5) + 1, 'Samsung', 'Apple', 'Nike', 'LG', 'Sony'),
    ROUND(500 + (id * 50), 2),
    ROUND(400 + (id * 40), 2),
    ROUND(3.5 + (id % 2) * 0.3, 2),
    100 + id,
    CONCAT('Supplier-', (id % 10) + 1),
    DATE_ADD('2021-01-01', INTERVAL id DAY),
    (id % 3) + 1,
    ROUND((id % 20) * 1.5, 2),
    1
FROM (
    SELECT @p := @p + 1 AS id
    FROM information_schema.tables, (SELECT @p := 0) x
    LIMIT 50
) t;

INSERT INTO orders
(customer_id,order_date,ship_date,order_status,payment_method,
 shipping_mode,shipping_cost,discount,tax,total_amount)
SELECT
    (id % 50) + 1,
    DATE_ADD('2023-01-01', INTERVAL id DAY),
    DATE_ADD('2023-01-03', INTERVAL id DAY),
    ELT((id%4)+1,'Delivered','Shipped','Cancelled','Returned'),
    ELT((id%4)+1,'Credit Card','UPI','Net Banking','COD'),
    ELT((id%3)+1,'Standard','Express','Same Day'),
    50 + (id % 20),
    id % 100,
    id % 50,
    1000 + (id * 10)
FROM (
    SELECT @o:=@o+1 id
    FROM information_schema.tables,(SELECT @o:=0) x
    LIMIT 500
) t;

-- ORDER ITEMS (1200+)
SET @oi = 0;

INSERT INTO order_items
(order_id, product_id, quantity, unit_price, total_price, profit)
SELECT
    (id % 500) + 1 AS order_id,      -- FIXED
    (id % 50) + 1 AS product_id,     -- FIXED
    (id % 5) + 1 AS quantity,
    ROUND(500 + (id * 5), 2) AS unit_price,
    ROUND(((id % 5) + 1) * (500 + (id * 5)), 2) AS total_price,
    ROUND(((id % 5) + 1) * 100, 2) AS profit
FROM (
    SELECT @oi := @oi + 1 AS id
    FROM information_schema.tables
    LIMIT 1200
) t;


/* ===============================
   5. POWER BI READY VIEW
================================ */

CREATE OR REPLACE VIEW ecommerce_sales_view AS
SELECT
    o.order_id,
    o.order_date,
    c.customer_id,
    CONCAT(c.first_name,' ',c.last_name) AS customer_name,
    c.state,
    c.region,
    p.product_name,
    p.category,
    p.sub_category,
    oi.quantity,
    oi.total_price AS sales,
    oi.profit
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id;

SET FOREIGN_KEY_CHECKS = 0;

SET @c = 0;
SET @p = 0;
SET @o = 0;
SET @oi = 0;

SELECT COUNT(*) FROM customers;     -- 50
SELECT COUNT(*) FROM products;      -- 50
SELECT COUNT(*) FROM orders;        -- 500
SELECT COUNT(*) FROM order_items;   -- 1200

select*from customers;

SELECT * FROM ecommerce_sales_view LIMIT 10;

