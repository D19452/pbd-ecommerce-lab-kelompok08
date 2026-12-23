-- ============================================================================
-- 04_tantangan_anti_ai.sql
-- BAB XII — Suntik Data Unik Kelompok 08 (SC-12) & 7 Tantangan Mandiri (T-1 s.d. T-7)
-- Kelompok 08:
--   - Driver    : Damar Jalu Barqiansyah (NIM: 250702027)
--   - Navigator : Fira Chiara Dwi Chatlina (NIM: 250702009)
-- Parameter Eksekusi: K = 08, HARGA_UNIK = 420000, STOK_UNIK = 4, QTY_UNIK = 2
-- ============================================================================

USE ecommerce_lab;

-- LANGKAH 0 (SC-12): Suntik Data Unik Kelompok 08
INSERT INTO customers (name, email, phone, city)
VALUES ('Kelompok 08 - DJB', 'k08@lab.local', NULL, 'Tangerang');
SET @cust_k08 = LAST_INSERT_ID();

INSERT INTO products (category_id, product_name, description, price, stock)
VALUES (5, 'Kit Praktikum K08', 'Kit praktikum basis data Kelompok 08', 420000, 4);
SET @prod_k08 = LAST_INSERT_ID();

INSERT INTO orders (customer_id, order_date, status)
VALUES (@cust_k08, NOW(), 'COMPLETED');
SET @ord_k08 = LAST_INSERT_ID();

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
(@ord_k08, @prod_k08, 2, 420000),
(@ord_k08, 2, 1, 150000);

INSERT INTO payments (order_id, payment_method, amount, payment_status, paid_at)
VALUES (@ord_k08, 'QRIS', 980000, 'PAID', NOW());

SELECT * FROM customers WHERE customer_id = @cust_k08;
SELECT * FROM products WHERE product_id = @prod_k08;
SELECT * FROM orders WHERE order_id = @ord_k08;
SELECT * FROM order_items WHERE order_id = @ord_k08;
SELECT * FROM payments WHERE order_id = @ord_k08;

-- T-1: Audit Ghost Customer (LEFT JOIN vs INNER JOIN)
SELECT c.customer_id, c.name, o.order_id
FROM customers AS c
LEFT JOIN orders AS o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;

SELECT DISTINCT c.customer_id, c.name
FROM customers AS c
INNER JOIN orders AS o ON c.customer_id = o.customer_id
ORDER BY c.customer_id;

-- T-2: Anomali Duplikasi Agregasi Finansial (The Revenue Duplication Bug)
-- Query Bug (Keliru: Rp24.750.000)
SELECT SUM(pay.amount) AS total_revenue_salah
FROM payments AS pay
INNER JOIN orders AS o ON pay.order_id = o.order_id
INNER JOIN order_items AS oi ON o.order_id = oi.order_id
WHERE pay.payment_status = 'PAID' AND o.status = 'COMPLETED';

-- Query Perbaikan (Riil: Rp12.375.000)
SELECT SUM(pay.amount) AS total_revenue_riil
FROM payments AS pay
INNER JOIN orders AS o ON pay.order_id = o.order_id
WHERE pay.payment_status = 'PAID' AND o.status = 'COMPLETED';

-- Bukti Nominal Duplikat di payments (Order 3 & 10 = Rp375.000)
SELECT amount, COUNT(*) AS jumlah_transaksi
FROM payments
WHERE payment_status = 'PAID'
GROUP BY amount
HAVING COUNT(*) > 1;

-- T-3: Deteksi Mismatch Pembayaran Kelompok 08 (Selisih Rp10.000)
SELECT o.order_id,
       SUM(oi.quantity * oi.unit_price) AS order_total,
       pay.amount AS payment_amount,
       SUM(oi.quantity * oi.unit_price) - IFNULL(pay.amount, 0) AS selisih,
       pay.payment_status,
       CASE
           WHEN pay.payment_id IS NULL THEN 'NO PAYMENT'
           WHEN pay.payment_status <> 'PAID' THEN 'NOT PAID'
           WHEN SUM(oi.quantity * oi.unit_price) <> pay.amount THEN 'MISMATCH'
           ELSE 'MATCH'
       END AS reconciliation_status
FROM orders AS o
INNER JOIN order_items AS oi ON o.order_id = oi.order_id
LEFT JOIN payments AS pay ON o.order_id = pay.order_id
GROUP BY o.order_id, pay.payment_id, pay.amount, pay.payment_status
HAVING reconciliation_status <> 'MATCH';

-- T-4: Simulasi Historical Price Drift (+25%)
UPDATE products
SET price = price * 1.25
WHERE product_name = 'Kit Praktikum K08';

SELECT o.order_id, p.product_name,
       p.price AS harga_katalog_baru,
       oi.unit_price AS harga_historis_transaksi,
       p.price - oi.unit_price AS selisih_kenaikan
FROM order_items AS oi
INNER JOIN products AS p ON oi.product_id = p.product_id
INNER JOIN orders AS o ON oi.order_id = o.order_id
WHERE p.product_name = 'Kit Praktikum K08';

-- T-5: Jebakan NOT IN Terhadap NULL
SELECT customer_id, name, phone
FROM customers
WHERE phone NOT IN ('08110001', NULL);

-- T-6: Prioritas Pengadaan Persediaan & Segmentasi Stok Kritis (stock <= 5)
SELECT p.product_id, p.product_name, c.category_name, p.stock,
       CASE
           WHEN p.stock = 0 THEN 'HABIS'
           ELSE 'KRITIS'
       END AS prioritas
FROM products AS p
INNER JOIN categories AS c ON p.category_id = c.category_id
WHERE p.stock <= 5
ORDER BY p.stock ASC, p.product_id ASC;

-- T-7: Optimasi Rentang Waktu & Full-Text Boolean vs LIKE
EXPLAIN SELECT * FROM orders WHERE MONTH(order_date) = 12 AND YEAR(order_date) = 2026;
EXPLAIN SELECT * FROM orders WHERE order_date >= '2026-12-01' AND order_date < '2027-01-01';

SELECT product_name, description FROM products
WHERE MATCH(product_name, description) AGAINST('+laptop -tas' IN BOOLEAN MODE);

SELECT product_name, description FROM products
WHERE (product_name LIKE '%laptop%' OR description LIKE '%laptop%')
  AND product_name NOT LIKE '%tas%'
  AND (description IS NULL OR description NOT LIKE '%tas%');
