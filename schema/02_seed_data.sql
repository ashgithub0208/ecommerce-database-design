-- ============================================================
-- E-Commerce DB — Seed / Sample Data
-- ============================================================
USE ecommerce_db;

-- ── Categories ───────────────────────────────────────────────
INSERT INTO categories (name, parent_id, description) VALUES
('Electronics',    NULL, 'All electronic devices'),
('Clothing',       NULL, 'Fashion and apparel'),
('Books',          NULL, 'Physical and digital books'),
('Home & Kitchen', NULL, 'Home appliances and kitchen tools'),
('Sports',         NULL, 'Sports and fitness equipment'),
('Smartphones',       1, 'Mobile phones'),
('Laptops',           1, 'Laptops and notebooks'),
('Men''s Clothing',   2, 'Clothing for men'),
('Women''s Clothing', 2, 'Clothing for women'),
('Fiction',           3, 'Fiction novels'),
('Programming',       3, 'Tech and programming books');

-- ── Users ────────────────────────────────────────────────────
INSERT INTO users (full_name, email, phone, password_hash) VALUES
('Ashmit Srivastava', 'ashmit@example.com',   '9876543210', SHA2('pass123',256)),
('Priya Sharma',      'priya@example.com',    '9123456780', SHA2('pass456',256)),
('Rahul Gupta',       'rahul@example.com',    '9234567890', SHA2('pass789',256)),
('Neha Singh',        'neha@example.com',     '9345678901', SHA2('passabc',256)),
('Amit Kumar',        'amit@example.com',     '9456789012', SHA2('passxyz',256));

-- ── Addresses ────────────────────────────────────────────────
INSERT INTO addresses (user_id, label, address_line, city, state, pincode, is_default) VALUES
(1, 'Home',   '12, Lal Bahadur Nagar', 'Lucknow',   'Uttar Pradesh', '226001', TRUE),
(2, 'Work',   '45, MG Road',           'Bengaluru',  'Karnataka',     '560001', TRUE),
(3, 'Home',   '7, Gandhi Nagar',       'Mumbai',     'Maharashtra',   '400001', TRUE),
(4, 'Home',   '3, Civil Lines',        'Delhi',      'Delhi',         '110001', TRUE),
(5, 'Home',   '22, Park Street',       'Kolkata',    'West Bengal',   '700016', TRUE);

-- ── Products ─────────────────────────────────────────────────
INSERT INTO products (category_id, name, description, price, stock_qty, sku, rating, rating_count) VALUES
(6,  'Samsung Galaxy S24',           'Latest flagship Android smartphone',          79999.00, 120, 'SKU-SM-S24',    4.5, 230),
(6,  'iPhone 15',                    'Apple iPhone 15 with Dynamic Island',         89999.00,  80, 'SKU-APL-15',    4.7, 540),
(6,  'OnePlus 12',                   'Flagship killer with Hasselblad camera',      64999.00, 200, 'SKU-OP-12',     4.4, 180),
(7,  'Dell XPS 15',                  '15-inch laptop, Intel i7, 16GB RAM',         125000.00,  40, 'SKU-DELL-XPS',  4.6, 95),
(7,  'MacBook Air M2',               'Apple MacBook Air with M2 chip',             119900.00,  55, 'SKU-MAC-M2',    4.8, 310),
(8,  'Levi''s 511 Slim Jeans',       'Classic slim fit denim jeans',                3499.00, 300, 'SKU-LV-511',    4.2, 450),
(9,  'Fabindia Kurta Set',           'Cotton kurta with palazzo pants',             2799.00, 250, 'SKU-FI-KS01',   4.3, 210),
(10, 'The Alchemist',                'Paulo Coelho - bestselling novel',             299.00, 500, 'SKU-BK-ALC',    4.9, 1200),
(11, 'Clean Code',                   'Robert C. Martin - software craftsmanship',   799.00, 180, 'SKU-BK-CC',     4.8, 650),
(4,  'Philips Air Fryer',            '4.1L digital air fryer',                     6499.00, 160, 'SKU-PH-AF',     4.4, 320),
(5,  'Adidas Ultraboost 23',         'Running shoes with boost cushioning',         9999.00, 220, 'SKU-AD-UB23',   4.6, 280);

-- ── Orders ───────────────────────────────────────────────────
INSERT INTO orders (user_id, address_id, status, total_amount, discount, tax, final_amount, order_date) VALUES
(1, 1, 'DELIVERED',       79999.00, 2000.00, 3960.00,  81959.00, '2024-11-15 10:30:00'),
(2, 2, 'DELIVERED',       89999.00,    0.00, 4500.00,  94499.00, '2024-11-20 14:15:00'),
(3, 3, 'SHIPPED',        134499.00, 5000.00, 6500.00, 135999.00, '2024-12-01 09:00:00'),
(4, 4, 'CONFIRMED',        6799.00,  300.00,  325.00,   6824.00, '2024-12-05 17:45:00'),
(5, 5, 'PENDING',         10798.00,    0.00,  539.90,  11337.90, '2024-12-10 11:20:00'),
(1, 1, 'DELIVERED',         799.00,    0.00,   39.95,    838.95, '2024-10-05 08:00:00'),
(2, 2, 'CANCELLED',       64999.00, 1000.00, 3200.00,  67199.00, '2024-09-12 16:30:00');

-- ── Order Items ──────────────────────────────────────────────
INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
(1, 1,  1, 79999.00),
(2, 2,  1, 89999.00),
(3, 5,  1,119900.00),
(3, 6,  2,  3499.00),
(3, 7,  1,  2799.00),
(4, 10, 1,  6499.00),
(4, 8,  1,   299.00),
(5, 11, 1,  9999.00),
(5, 8,  1,   799.00),
(6, 9,  1,   799.00),
(7, 3,  1, 64999.00);

-- ── Payments ─────────────────────────────────────────────────
INSERT INTO payments (order_id, method, status, amount, transaction_ref, paid_at) VALUES
(1, 'UPI',         'SUCCESS',  81959.00, 'UPI20241115ASHMIT01', '2024-11-15 10:32:00'),
(2, 'CREDIT_CARD', 'SUCCESS',  94499.00, 'CC20241120PRIYA01',   '2024-11-20 14:17:00'),
(3, 'NET_BANKING', 'SUCCESS', 135999.00, 'NB20241201RAHUL01',   '2024-12-01 09:02:00'),
(4, 'UPI',         'SUCCESS',   6824.00, 'UPI20241205NEHA01',   '2024-12-05 17:47:00'),
(5, 'COD',         'PENDING',  11337.90,  NULL,                  NULL),
(6, 'UPI',         'SUCCESS',    838.95, 'UPI20241005ASHMIT02', '2024-10-05 08:01:00'),
(7, 'DEBIT_CARD',  'REFUNDED',  67199.00, 'DC20240912AMIT01',   '2024-09-12 16:32:00');

-- ── Reviews ──────────────────────────────────────────────────
INSERT INTO reviews (product_id, user_id, order_id, rating, title, body) VALUES
(1, 1, 1, 5, 'Excellent phone!', 'The Samsung S24 is blazing fast. Camera quality is exceptional.'),
(2, 2, 2, 5, 'Best iPhone yet', 'Dynamic Island is actually useful. Battery life improved a lot.'),
(5, 3, 3, 5, 'MacBook M2 is a beast', 'Crazy battery life. Runs everything silently. Best laptop I have owned.'),
(9, 1, 6, 4, 'Must-read for devs', 'Clean Code transformed how I write Java. Highly recommended for freshers.');

-- ── Coupons ──────────────────────────────────────────────────
INSERT INTO coupons (code, discount_pct, max_uses, valid_from, valid_till) VALUES
('WELCOME10',  10.00, 1000, '2024-01-01', '2024-12-31'),
('SAVE20',     20.00,  500, '2024-11-01', '2024-11-30'),
('NEWUSER15',  15.00, 2000, '2024-01-01', '2025-12-31');
