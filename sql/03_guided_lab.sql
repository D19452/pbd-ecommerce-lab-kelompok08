-- ============================================================================
-- 03_guided_lab.sql
-- Guided Hands-on Laboratory (BAB IV s.d. BAB XI / SC-4 s.d. SC-11)
-- Kelompok 08: Damar Jalu Barqiansyah (250702027) & Fira Chiara Dwi Chatlina (250702009)
-- ============================================================================

USE ecommerce_lab;

-- BAB IV: Retrieval, Filtering, DML Aman (SC-4)
INSERT INTO customers (name, email, city) VALUES ('Customer Testing', 'test@example.com', 'Bekasi');
SELECT LAST_INSERT_ID();
UPDATE customers SET city = 'Jakarta' WHERE email = 'test@example.com';
DELETE FROM customers WHERE email = 'test@example.com';
SELECT COUNT(*) FROM customers;

SELECT product_name, price, stock FROM products
WHERE (category_id = 1 OR category_id = 4) AND stock > 0
ORDER BY price DESC, product_id ASC LIMIT 5;

SELECT product_name, price, stock FROM products
WHERE category_id = 1 OR category_id = 4 AND stock > 0
ORDER BY price DESC, product_id ASC LIMIT 5;

SELECT customer_id, name, phone FROM customers WHERE phone IS NULL;
SELECT customer_id, name, phone FROM customers WHERE phone = NULL;

SELECT product_name, price, stock, description FROM products
WHERE stock > 0 AND description IS NOT NULL
ORDER BY price ASC LIMIT 3;

-- BAB V: SQL Functions, CASE, IFNULL (SC-5)
SELECT product_name, stock,
CASE
    WHEN stock = 0 THEN 'HABIS'
    WHEN stock <= 5 THEN 'KRITIS'
    WHEN stock <= 20 THEN 'RENDAH'
    ELSE 'AMAN'
END AS stock_status
FROM products;

SELECT name, IFNULL(phone, 'Belum Diisi') AS phone_display FROM customers;
SELECT name, phone FROM customers;

SELECT product_name, price, ROUND(price * 0.88, 2) AS harga_diskon_12
FROM products WHERE category_id = 1;

-- BAB VI: Aggregate, GROUP BY, HAVING (SC-6)
SELECT COUNT(*) AS total, COUNT(phone) AS with_phone, COUNT(DISTINCT city) AS cities FROM customers;
SELECT SUM(stock) AS total_stock, SUM(price * stock) AS inventory_value FROM products;
SELECT AVG(price) AS avg_price, MIN(price) AS min_price, MAX(price) AS max_price FROM products;

SELECT category_id, COUNT(*) AS total_products, AVG(price) AS avg_price
FROM products WHERE stock > 0 GROUP BY category_id HAVING AVG(price) > 100000;

SELECT city, COUNT(*) AS jumlah_pelanggan
FROM customers GROUP BY city HAVING COUNT(*) > 1 ORDER BY jumlah_pelanggan DESC;

-- BAB VII: Relational Query & JOIN (SC-7)
SELECT o.order_id, c.name AS customer, cat.category_name, p.product_name,
       oi.quantity, oi.unit_price, oi.quantity * oi.unit_price AS subtotal,
       o.status AS order_status, pay.payment_method, pay.payment_status
FROM orders AS o
INNER JOIN customers AS c ON o.customer_id = c.customer_id
INNER JOIN order_items AS oi ON o.order_id = oi.order_id
INNER JOIN products AS p ON oi.product_id = p.product_id
INNER JOIN categories AS cat ON p.category_id = cat.category_id
LEFT JOIN payments AS pay ON o.order_id = pay.order_id
ORDER BY o.order_id, oi.item_id;

SELECT c.customer_id, c.name FROM customers AS c
LEFT JOIN orders AS o ON c.customer_id = o.customer_id WHERE o.order_id IS NULL;

SELECT p.product_id, p.product_name FROM products AS p
LEFT JOIN order_items AS oi ON p.product_id = oi.product_id WHERE oi.item_id IS NULL;

SELECT COUNT(*) AS cross_rows FROM customers CROSS JOIN categories;

SELECT c1.name AS customer_1, c2.name AS customer_2, c1.city
FROM customers AS c1
INNER JOIN customers AS c2 ON c1.city = c2.city AND c1.customer_id < c2.customer_id;

-- BAB VIII: Business Intelligence & Rekonsiliasi Pembayaran (SC-8)
SELECT YEAR(o.order_date) AS tahun, MONTH(o.order_date) AS bulan,
       COUNT(DISTINCT o.order_id) AS total_orders,
       SUM(oi.quantity * oi.unit_price) AS revenue
FROM orders AS o
INNER JOIN order_items AS oi ON o.order_id = oi.order_id
INNER JOIN payments AS pay ON o.order_id = pay.order_id
WHERE o.status = 'COMPLETED' AND pay.payment_status = 'PAID'
GROUP BY YEAR(o.order_date), MONTH(o.order_date)
ORDER BY tahun, bulan;

SELECT o.order_id, SUM(oi.quantity * oi.unit_price) AS order_total,
       pay.amount AS payment_amount, pay.payment_status,
       CASE
           WHEN pay.payment_id IS NULL THEN 'NO PAYMENT'
           WHEN pay.payment_status <> 'PAID' THEN 'NOT PAID'
           WHEN SUM(oi.quantity * oi.unit_price) <> pay.amount THEN 'MISMATCH'
           ELSE 'MATCH'
       END AS reconciliation_status
FROM orders AS o
INNER JOIN order_items AS oi ON o.order_id = oi.order_id
LEFT JOIN payments AS pay ON o.order_id = pay.order_id
GROUP BY o.order_id, pay.payment_id, pay.amount, pay.payment_status;

-- BAB IX: Pengujian Integritas Constraint & ALTER TABLE (SC-9)
-- (Baris 1 s.d. 4 di bawah ini diharapkan menghasilkan ERROR 1062, 3819, 1452, 1451)
-- INSERT INTO customers (name, email, city) VALUES ('Ahmad Duplicate', 'ahmad@example.com', 'Bekasi');
-- INSERT INTO products (category_id, product_name, price, stock) VALUES (1, 'Produk Invalid', -10000, 10);
-- UPDATE products SET stock = -5 WHERE product_id = 1;
-- INSERT INTO orders (customer_id, status) VALUES (999, 'PENDING');
-- DELETE FROM customers WHERE customer_id = 1;

START TRANSACTION;
INSERT INTO orders (customer_id, status) VALUES (8, 'PENDING');
SET @test_order_id = LAST_INSERT_ID();
INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES (@test_order_id, 2, 1, 150000);
DELETE FROM orders WHERE order_id = @test_order_id;
SELECT * FROM order_items WHERE order_id = @test_order_id;
ROLLBACK;

ALTER TABLE customers ADD CONSTRAINT chk_customer_name CHECK (CHAR_LENGTH(TRIM(name)) > 0);

-- BAB X: Index, EXPLAIN & Full-Text Search (SC-10)
SHOW INDEX FROM products;
EXPLAIN SELECT * FROM products WHERE product_name = 'Buku SQL';
CREATE INDEX idx_product_name ON products(product_name);
EXPLAIN SELECT * FROM products WHERE product_name = 'Buku SQL';
DROP INDEX idx_product_name ON products;

CREATE INDEX idx_order_status_date ON orders(status, order_date);
EXPLAIN SELECT * FROM orders WHERE status = 'COMPLETED' AND MONTH(order_date) = 11 AND YEAR(order_date) = 2026;
EXPLAIN SELECT * FROM orders WHERE status = 'COMPLETED' AND order_date >= '2026-11-01' AND order_date < '2026-12-01';

ALTER TABLE products ADD FULLTEXT INDEX idx_product_search (product_name, description);
SELECT product_name, description,
       MATCH(product_name, description) AGAINST('laptop' IN NATURAL LANGUAGE MODE) AS relevance_score
FROM products
WHERE MATCH(product_name, description) AGAINST('laptop' IN NATURAL LANGUAGE MODE)
ORDER BY relevance_score DESC;

SELECT product_name, description FROM products
WHERE MATCH(product_name, description) AGAINST('+laptop -tas' IN BOOLEAN MODE);

-- BAB XI: Transaction Management (SC-11)
START TRANSACTION;
SELECT product_id, price, stock FROM products WHERE product_id = 2 FOR UPDATE;
INSERT INTO orders (customer_id, status) VALUES (8, 'PENDING');
SET @new_order_id = LAST_INSERT_ID();
INSERT INTO order_items (order_id, product_id, quantity, unit_price)
SELECT @new_order_id, product_id, 2, price FROM products WHERE product_id = 2;
UPDATE products SET stock = stock - 2 WHERE product_id = 2 AND stock >= 2;
SELECT ROW_COUNT() AS updated_rows;
SELECT product_name, stock FROM products WHERE product_id = 2;
ROLLBACK;
SELECT product_name, stock FROM products WHERE product_id = 2;
