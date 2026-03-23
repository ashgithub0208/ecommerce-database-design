-- ============================================================
-- E-Commerce Database Design
-- Author: Ashmit Srivastava
-- Schema Version: 1.0
-- ============================================================

CREATE DATABASE IF NOT EXISTS ecommerce_db;
USE ecommerce_db;

-- ── 1. USERS ─────────────────────────────────────────────────
CREATE TABLE users (
    user_id     INT           AUTO_INCREMENT PRIMARY KEY,
    full_name   VARCHAR(100)  NOT NULL,
    email       VARCHAR(150)  NOT NULL UNIQUE,
    phone       VARCHAR(15),
    password_hash VARCHAR(255) NOT NULL,
    is_active   BOOLEAN       DEFAULT TRUE,
    created_at  TIMESTAMP     DEFAULT CURRENT_TIMESTAMP,
    updated_at  TIMESTAMP     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    INDEX idx_email (email)
);

-- ── 2. ADDRESSES ─────────────────────────────────────────────
CREATE TABLE addresses (
    address_id   INT          AUTO_INCREMENT PRIMARY KEY,
    user_id      INT          NOT NULL,
    label        VARCHAR(30)  DEFAULT 'Home',   -- Home / Work / Other
    address_line VARCHAR(255) NOT NULL,
    city         VARCHAR(100) NOT NULL,
    state        VARCHAR(100) NOT NULL,
    pincode      VARCHAR(10)  NOT NULL,
    is_default   BOOLEAN      DEFAULT FALSE,

    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    INDEX idx_user_id (user_id)
);

-- ── 3. CATEGORIES ────────────────────────────────────────────
CREATE TABLE categories (
    category_id   INT         AUTO_INCREMENT PRIMARY KEY,
    name          VARCHAR(100) NOT NULL UNIQUE,
    parent_id     INT          DEFAULT NULL,           -- for sub-categories
    description   TEXT,

    FOREIGN KEY (parent_id) REFERENCES categories(category_id) ON DELETE SET NULL
);

-- ── 4. PRODUCTS ──────────────────────────────────────────────
CREATE TABLE products (
    product_id    INT           AUTO_INCREMENT PRIMARY KEY,
    category_id   INT           NOT NULL,
    name          VARCHAR(200)  NOT NULL,
    description   TEXT,
    price         DECIMAL(10,2) NOT NULL,
    stock_qty     INT           NOT NULL DEFAULT 0,
    sku           VARCHAR(50)   UNIQUE,
    rating        DECIMAL(3,2)  DEFAULT 0.00,
    rating_count  INT           DEFAULT 0,
    is_active     BOOLEAN       DEFAULT TRUE,
    created_at    TIMESTAMP     DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (category_id) REFERENCES categories(category_id),
    INDEX idx_category  (category_id),
    INDEX idx_price     (price),
    CONSTRAINT chk_price     CHECK (price >= 0),
    CONSTRAINT chk_stock     CHECK (stock_qty >= 0),
    CONSTRAINT chk_rating    CHECK (rating BETWEEN 0 AND 5)
);

-- ── 5. INVENTORY LOG ─────────────────────────────────────────
CREATE TABLE inventory_log (
    log_id       INT          AUTO_INCREMENT PRIMARY KEY,
    product_id   INT          NOT NULL,
    change_qty   INT          NOT NULL,   -- positive = restock, negative = sold
    reason       VARCHAR(100),
    logged_at    TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- ── 6. ORDERS ────────────────────────────────────────────────
CREATE TABLE orders (
    order_id      INT           AUTO_INCREMENT PRIMARY KEY,
    user_id       INT           NOT NULL,
    address_id    INT,
    status        ENUM('PENDING','CONFIRMED','SHIPPED','OUT_FOR_DELIVERY','DELIVERED','CANCELLED','RETURNED')
                  NOT NULL DEFAULT 'PENDING',
    total_amount  DECIMAL(12,2) NOT NULL,
    discount      DECIMAL(10,2) DEFAULT 0.00,
    tax           DECIMAL(10,2) DEFAULT 0.00,
    final_amount  DECIMAL(12,2) NOT NULL,
    notes         TEXT,
    order_date    TIMESTAMP     DEFAULT CURRENT_TIMESTAMP,
    updated_at    TIMESTAMP     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    FOREIGN KEY (user_id)    REFERENCES users(user_id),
    FOREIGN KEY (address_id) REFERENCES addresses(address_id),
    INDEX idx_user_id    (user_id),
    INDEX idx_status     (status),
    INDEX idx_order_date (order_date)
);

-- ── 7. ORDER ITEMS ───────────────────────────────────────────
CREATE TABLE order_items (
    item_id     INT           AUTO_INCREMENT PRIMARY KEY,
    order_id    INT           NOT NULL,
    product_id  INT           NOT NULL,
    quantity    INT           NOT NULL,
    unit_price  DECIMAL(10,2) NOT NULL,   -- price at time of order
    subtotal    DECIMAL(12,2) GENERATED ALWAYS AS (quantity * unit_price) STORED,

    FOREIGN KEY (order_id)   REFERENCES orders(order_id)   ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(product_id),
    INDEX idx_order_id   (order_id),
    INDEX idx_product_id (product_id),
    CONSTRAINT chk_qty CHECK (quantity > 0)
);

-- ── 8. PAYMENTS ──────────────────────────────────────────────
CREATE TABLE payments (
    payment_id     INT           AUTO_INCREMENT PRIMARY KEY,
    order_id       INT           NOT NULL UNIQUE,
    method         ENUM('UPI','CREDIT_CARD','DEBIT_CARD','NET_BANKING','COD','WALLET')
                   NOT NULL,
    status         ENUM('PENDING','SUCCESS','FAILED','REFUNDED') NOT NULL DEFAULT 'PENDING',
    amount         DECIMAL(12,2) NOT NULL,
    transaction_ref VARCHAR(100),
    paid_at        TIMESTAMP,

    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

-- ── 9. REVIEWS ───────────────────────────────────────────────
CREATE TABLE reviews (
    review_id   INT       AUTO_INCREMENT PRIMARY KEY,
    product_id  INT       NOT NULL,
    user_id     INT       NOT NULL,
    order_id    INT       NOT NULL,           -- only reviewed buyers
    rating      TINYINT   NOT NULL,
    title       VARCHAR(150),
    body        TEXT,
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (product_id) REFERENCES products(product_id),
    FOREIGN KEY (user_id)    REFERENCES users(user_id),
    FOREIGN KEY (order_id)   REFERENCES orders(order_id),
    UNIQUE KEY uniq_user_product (user_id, product_id),   -- one review per product per user
    CONSTRAINT chk_review_rating CHECK (rating BETWEEN 1 AND 5)
);

-- ── 10. COUPONS ──────────────────────────────────────────────
CREATE TABLE coupons (
    coupon_id    INT           AUTO_INCREMENT PRIMARY KEY,
    code         VARCHAR(20)   NOT NULL UNIQUE,
    discount_pct DECIMAL(5,2)  NOT NULL,       -- e.g. 15.00 = 15%
    max_uses     INT           DEFAULT 100,
    used_count   INT           DEFAULT 0,
    valid_from   DATE          NOT NULL,
    valid_till   DATE          NOT NULL,
    is_active    BOOLEAN       DEFAULT TRUE,

    CONSTRAINT chk_discount CHECK (discount_pct BETWEEN 1 AND 100)
);
