CREATE DATABASE olist;
USE olist;

CREATE TABLE customers (
  customer_id VARCHAR(50) PRIMARY KEY,
  customer_unique_id VARCHAR(50),
  customer_zip_code_prefix VARCHAR(10),
  customer_city VARCHAR(100),
  customer_state VARCHAR(5)
);

CREATE TABLE orders (
  order_id VARCHAR(50) PRIMARY KEY,
  customer_id VARCHAR(50),
  order_status VARCHAR(20),
  order_purchase_timestamp DATETIME,
  order_approved_at DATETIME,
  order_delivered_carrier_date DATETIME,
  order_delivered_customer_date DATETIME,
  order_estimated_delivery_date DATETIME
);

CREATE TABLE order_items (
  order_id VARCHAR(50),
  order_item_id INT,
  product_id VARCHAR(50),
  seller_id VARCHAR(50),
  shipping_limit_date DATETIME,
  price DECIMAL(10,2),
  freight_value DECIMAL(10,2)
);

CREATE TABLE order_payments (
  order_id VARCHAR(50),
  payment_sequential INT,
  payment_type VARCHAR(30),
  payment_installments INT,
  payment_value DECIMAL(10,2)
);

CREATE TABLE order_reviews (
  review_id VARCHAR(50),
  order_id VARCHAR(50),
  review_score INT,
  review_comment_title TEXT,
  review_comment_message TEXT,
  review_creation_date DATETIME,
  review_answer_timestamp DATETIME
);

CREATE TABLE products (
  product_id VARCHAR(50) PRIMARY KEY,
  product_category_name VARCHAR(100),
  product_name_length INT,
  product_description_length INT,
  product_photos_qty INT,
  product_weight_g INT,
  product_length_cm INT,
  product_height_cm INT,
  product_width_cm INT
);

CREATE TABLE sellers (
  seller_id VARCHAR(50) PRIMARY KEY,
  seller_zip_code_prefix VARCHAR(10),
  seller_city VARCHAR(100),
  seller_state VARCHAR(5)
);

CREATE TABLE category_translation (
  product_category_name VARCHAR(100) PRIMARY KEY,
  product_category_name_english VARCHAR(100)
);

SHOW TABLES;

SET GLOBAL local_infile = 1;
SHOW VARIABLES LIKE 'local_infile';

LOAD DATA LOCAL INFILE 'D:/eCommerceSales/product_category_name_translation.csv'
INTO TABLE category_translation
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

SELECT COUNT(*) FROM category_translation;
SELECT * FROM category_translation LIMIT 5;

LOAD DATA LOCAL INFILE 'D:/eCommerceSales/olist_customers_dataset.csv'
INTO TABLE customers
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE 'D:/eCommerceSales/olist_sellers_dataset.csv'
INTO TABLE sellers
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

SELECT COUNT(*) FROM customers;
SELECT COUNT(*) FROM sellers;

SELECT * FROM customers LIMIT 5;
SELECT * FROM sellers LIMIT 5;

LOAD DATA LOCAL INFILE 'D:/eCommerceSales/olist_orders_dataset.csv'
INTO TABLE orders
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(order_id, customer_id, order_status, order_purchase_timestamp,
 @approved, @carrier, @delivered, order_estimated_delivery_date)
SET order_approved_at = NULLIF(@approved, ''),
    order_delivered_carrier_date = NULLIF(@carrier, ''),
    order_delivered_customer_date = NULLIF(@delivered, '');

SELECT COUNT(*) FROM orders;

SELECT * FROM orders ;

SELECT order_status, COUNT(*) AS cnt
FROM orders
GROUP BY order_status
ORDER BY cnt DESC;

SELECT COUNT(*) AS null_delivery_dates
FROM orders
WHERE order_delivered_customer_date IS NULL;

LOAD DATA LOCAL INFILE 'D:/eCommerceSales/olist_order_items_dataset.csv'
INTO TABLE order_items
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE 'D:/eCommerceSales/olist_order_payments_dataset.csv'
INTO TABLE order_payments
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;


SELECT COUNT(*) FROM order_items;
SELECT COUNT(*) FROM order_payments;

SELECT * FROM order_items LIMIT 5;
SELECT * FROM order_payments LIMIT 5;

SELECT payment_type, COUNT(*) AS cnt
FROM order_payments
GROUP BY payment_type
ORDER BY cnt DESC;

SELECT ROUND(SUM(price), 2) AS total_price, ROUND(SUM(freight_value), 2) AS total_freight
FROM order_items;

USE olist;

LOAD DATA LOCAL INFILE 'D:/eCommerceSales/olist_products_dataset.csv'
INTO TABLE products
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(product_id, @cat, @a, @b, @c, @d, @e, @f, @g)
SET product_category_name = NULLIF(@cat, ''),
    product_name_length = NULLIF(@a, ''),
    product_description_length = NULLIF(@b, ''),
    product_photos_qty = NULLIF(@c, ''),
    product_weight_g = NULLIF(@d, ''),
    product_length_cm = NULLIF(@e, ''),
    product_height_cm = NULLIF(@f, ''),
    product_width_cm = NULLIF(@g, '');

SELECT COUNT(*) FROM products;

SELECT * FROM products LIMIT 5;

SELECT COUNT(*) AS missing_category
FROM products
WHERE product_category_name IS NULL;

SELECT COUNT(*) AS missing_weight
FROM products
WHERE product_weight_g IS NULL;


USE olist;

LOAD DATA LOCAL INFILE 'D:/eCommerceSales/olist_order_reviews_dataset.csv'
INTO TABLE order_reviews
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

SELECT COUNT(*) FROM order_reviews;

SELECT COUNT(DISTINCT order_id) AS distinct_orders FROM order_reviews;

SELECT review_score, COUNT(*) AS cnt
FROM order_reviews
GROUP BY review_score
ORDER BY review_score;

SELECT review_id, order_id, review_score, review_creation_date
FROM order_reviews
LIMIT 5;

USE olist;

CREATE INDEX idx_orders_cust    ON orders(customer_id);
CREATE INDEX idx_orders_status  ON orders(order_status);
CREATE INDEX idx_items_order    ON order_items(order_id);
CREATE INDEX idx_items_product  ON order_items(product_id);
CREATE INDEX idx_items_seller   ON order_items(seller_id);
CREATE INDEX idx_pay_order      ON order_payments(order_id);
CREATE INDEX idx_rev_order      ON order_reviews(order_id);
CREATE INDEX idx_cust_unique    ON customers(customer_unique_id);

SHOW INDEX FROM order_items;
SHOW INDEX FROM orders;

SELECT COUNT(*) AS orders,
       MIN(order_purchase_timestamp) AS first_order,
       MAX(order_purchase_timestamp) AS last_order
FROM orders;

SELECT DATE_FORMAT(order_purchase_timestamp, '%Y-%m') AS month,
       COUNT(*) AS orders
FROM orders
GROUP BY month
ORDER BY month;

SELECT COUNT(*) AS orders_without_items
FROM orders o
LEFT JOIN order_items oi ON o.order_id = oi.order_id
WHERE oi.order_id IS NULL;

SELECT COUNT(*) AS orders_with_multiple_reviews
FROM (
  SELECT order_id
  FROM order_reviews
  GROUP BY order_id
  HAVING COUNT(*) > 1
) t;

SELECT COUNT(*) AS delivered_but_no_date
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NULL;
  
