-- ============================================================================
-- 02_seed_data.sql
-- Dataset Awal E-Commerce Order Management System (ecommerce_lab)
-- Kelompok 08: Damar Jalu Barqiansyah (250702027) & Fira Chiara Dwi Chatlina (250702009)
-- ============================================================================

USE ecommerce_lab;

INSERT INTO customers (name, email, phone, city) VALUES
('Ahmad Fauzan', 'ahmad@example.com', '08110001', 'Bekasi'),
('Budi Santoso', 'budi@example.com', '08110002', 'Jakarta'),
('Citra Amelia', 'citra@example.com', NULL, 'Bandung'),
('Dewi Lestari', 'dewi@example.com', '08110004', 'Bekasi'),
('Eko Pratama', 'eko@example.com', NULL, 'Depok'),
('Fajar Ramadhan', 'fajar@example.com', '08110006', 'Bogor'),
('Gita Putri', 'gita@example.com', '08110007', 'Jakarta'),
('Hana Aulia', 'hana@example.com', NULL, 'Bekasi');

INSERT INTO categories (category_name) VALUES
('Elektronik'), ('Fashion'), ('Makanan'), ('Buku'), ('Aksesoris');

INSERT INTO products (category_id, product_name, description, price, stock) VALUES
(1, 'Laptop Pro', 'Laptop untuk programmer', 8500000, 10),
(1, 'Mouse Wireless', 'Mouse wireless ergonomis', 150000, 30),
(1, 'Keyboard Mechanical', 'Keyboard untuk programmer', 450000, 15),
(2, 'Kaos Polos', 'Kaos katun premium', 75000, 50),
(2, 'Jaket Hoodie', 'Jaket kasual premium', 250000, 8),
(3, 'Kopi Arabika', 'Kopi premium Indonesia', 85000, 20),
(3, 'Teh Hijau', 'Minuman teh alami', 35000, 0),
(4, 'Buku SQL', 'Panduan belajar database SQL', 120000, 25),
(4, 'Buku Python', 'Panduan belajar programming', 135000, 12),
(5, 'Tas Laptop', 'Tas pelindung laptop', 180000, 5),
(5, 'Kabel USB', NULL, 45000, 40),
(5, 'Headset Gaming', NULL, 350000, 0);

INSERT INTO orders (customer_id, order_date, status) VALUES
(1, '2026-10-01 09:00:00', 'COMPLETED'),
(2, '2026-10-03 10:30:00', 'COMPLETED'),
(1, '2026-10-05 14:00:00', 'COMPLETED'),
(3, '2026-10-10 11:00:00', 'CANCELLED'),
(4, '2026-11-01 08:30:00', 'COMPLETED'),
(5, '2026-11-03 12:00:00', 'PENDING'),
(2, '2026-11-07 13:00:00', 'COMPLETED'),
(6, '2026-11-12 15:00:00', 'COMPLETED'),
(7, '2026-12-01 09:00:00', 'PENDING'),
(1, '2026-12-05 10:00:00', 'COMPLETED');

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
(1, 1, 1, 8500000), (1, 2, 2, 150000),
(2, 4, 3, 75000), (2, 5, 1, 250000),
(3, 8, 2, 120000), (3, 9, 1, 135000),
(4, 3, 1, 450000),
(5, 6, 4, 85000), (5, 7, 2, 35000),
(6, 10, 1, 180000),
(7, 2, 2, 150000), (7, 3, 1, 450000),
(8, 8, 1, 120000), (8, 11, 2, 45000),
(9, 5, 2, 250000),
(10, 6, 3, 85000), (10, 8, 1, 120000);

INSERT INTO payments (order_id, payment_method, amount, payment_status, paid_at) VALUES
(1, 'TRANSFER', 8800000, 'PAID', '2026-10-01 09:10:00'),
(2, 'QRIS', 475000, 'PAID', '2026-10-03 10:40:00'),
(3, 'QRIS', 375000, 'PAID', '2026-10-05 14:10:00'),
(4, 'TRANSFER', 450000, 'FAILED', NULL),
(5, 'QRIS', 410000, 'PAID', '2026-11-01 08:40:00'),
(6, 'TRANSFER', 180000, 'UNPAID', NULL),
(7, 'TRANSFER', 750000, 'PAID', '2026-11-07 13:10:00'),
(8, 'QRIS', 210000, 'PAID', '2026-11-12 15:10:00'),
(10, 'QRIS', 375000, 'PAID', '2026-12-05 10:10:00');

-- Verifikasi Volume Data Awal (SC-3: 8, 5, 12, 10, 17, 9)
SELECT 'customers' AS tabel, COUNT(*) AS jml FROM customers
UNION ALL SELECT 'categories', COUNT(*) FROM categories
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'orders', COUNT(*) FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL SELECT 'payments', COUNT(*) FROM payments;
