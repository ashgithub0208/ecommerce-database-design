-- ============================================================
-- E-Commerce DB — Stored Procedures & Triggers
-- Author: Ashmit Srivastava
-- ============================================================
USE ecommerce_db;

DELIMITER $$

-- ── PROCEDURE 1: Place Order ─────────────────────────────────
-- Validates stock, creates order + items atomically
CREATE PROCEDURE sp_place_order(
    IN  p_user_id    INT,
    IN  p_address_id INT,
    OUT p_order_id   INT,
    OUT p_message    VARCHAR(255)
)
BEGIN
    -- Error handler: rollback on any SQL error
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_message = 'Order failed due to a database error.';
        SET p_order_id = -1;
    END;

    START TRANSACTION;

    -- Create the order (items added separately via sp_add_order_item)
    INSERT INTO orders (user_id, address_id, status, total_amount, final_amount)
    VALUES (p_user_id, p_address_id, 'PENDING', 0.00, 0.00);

    SET p_order_id = LAST_INSERT_ID();
    SET p_message  = CONCAT('Order #', p_order_id, ' created successfully.');

    COMMIT;
END$$


-- ── PROCEDURE 2: Add Item to Order ───────────────────────────
CREATE PROCEDURE sp_add_order_item(
    IN  p_order_id   INT,
    IN  p_product_id INT,
    IN  p_quantity   INT,
    OUT p_message    VARCHAR(255)
)
BEGIN
    DECLARE v_stock     INT;
    DECLARE v_price     DECIMAL(10,2);
    DECLARE v_subtotal  DECIMAL(12,2);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_message = 'Failed to add item.';
    END;

    -- Check stock
    SELECT stock_qty, price INTO v_stock, v_price
    FROM products WHERE product_id = p_product_id FOR UPDATE;

    IF v_stock < p_quantity THEN
        SET p_message = CONCAT('Insufficient stock. Available: ', v_stock);
    ELSE
        START TRANSACTION;

        SET v_subtotal = v_price * p_quantity;

        INSERT INTO order_items (order_id, product_id, quantity, unit_price)
        VALUES (p_order_id, p_product_id, p_quantity, v_price);

        -- Deduct stock
        UPDATE products SET stock_qty = stock_qty - p_quantity
        WHERE product_id = p_product_id;

        -- Log inventory change
        INSERT INTO inventory_log (product_id, change_qty, reason)
        VALUES (p_product_id, -p_quantity, CONCAT('Order #', p_order_id));

        -- Update order total
        UPDATE orders
        SET total_amount  = total_amount + v_subtotal,
            final_amount  = final_amount + v_subtotal
        WHERE order_id = p_order_id;

        COMMIT;
        SET p_message = 'Item added successfully.';
    END IF;
END$$


-- ── PROCEDURE 3: Cancel Order ────────────────────────────────
-- Cancels order, restores stock, triggers refund
CREATE PROCEDURE sp_cancel_order(
    IN  p_order_id INT,
    OUT p_message  VARCHAR(255)
)
BEGIN
    DECLARE v_status VARCHAR(20);

    SELECT status INTO v_status FROM orders WHERE order_id = p_order_id;

    IF v_status IN ('DELIVERED', 'RETURNED') THEN
        SET p_message = 'Cannot cancel a delivered or returned order.';
    ELSEIF v_status = 'CANCELLED' THEN
        SET p_message = 'Order is already cancelled.';
    ELSE
        START TRANSACTION;

        -- Restore stock for each item
        UPDATE products p
        JOIN order_items oi ON p.product_id = oi.product_id
        SET p.stock_qty = p.stock_qty + oi.quantity
        WHERE oi.order_id = p_order_id;

        -- Log inventory restoration
        INSERT INTO inventory_log (product_id, change_qty, reason)
        SELECT product_id, quantity, CONCAT('Cancelled Order #', p_order_id)
        FROM order_items WHERE order_id = p_order_id;

        -- Update order status
        UPDATE orders SET status = 'CANCELLED' WHERE order_id = p_order_id;

        -- Trigger refund if payment was successful
        UPDATE payments
        SET status = 'REFUNDED'
        WHERE order_id = p_order_id AND status = 'SUCCESS';

        COMMIT;
        SET p_message = CONCAT('Order #', p_order_id, ' cancelled and stock restored.');
    END IF;
END$$


-- ── TRIGGER 1: Auto-update product rating on new review ──────
CREATE TRIGGER trg_update_product_rating
AFTER INSERT ON reviews
FOR EACH ROW
BEGIN
    UPDATE products
    SET rating = (
            SELECT ROUND(AVG(rating), 2)
            FROM reviews WHERE product_id = NEW.product_id
        ),
        rating_count = (
            SELECT COUNT(*) FROM reviews WHERE product_id = NEW.product_id
        )
    WHERE product_id = NEW.product_id;
END$$


-- ── TRIGGER 2: Prevent negative stock ────────────────────────
CREATE TRIGGER trg_prevent_negative_stock
BEFORE UPDATE ON products
FOR EACH ROW
BEGIN
    IF NEW.stock_qty < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Stock quantity cannot be negative.';
    END IF;
END$$


-- ── TRIGGER 3: Log order status changes ──────────────────────
-- (requires an order_status_log table)
CREATE TABLE IF NOT EXISTS order_status_log (
    log_id     INT AUTO_INCREMENT PRIMARY KEY,
    order_id   INT NOT NULL,
    old_status VARCHAR(30),
    new_status VARCHAR(30),
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
)$$

CREATE TRIGGER trg_log_order_status
AFTER UPDATE ON orders
FOR EACH ROW
BEGIN
    IF OLD.status <> NEW.status THEN
        INSERT INTO order_status_log (order_id, old_status, new_status)
        VALUES (NEW.order_id, OLD.status, NEW.status);
    END IF;
END$$

DELIMITER ;

-- ── View: Active Products with Category ──────────────────────
CREATE OR REPLACE VIEW vw_active_products AS
SELECT
    p.product_id,
    p.name          AS product_name,
    c.name          AS category,
    p.price,
    p.stock_qty,
    p.rating,
    p.rating_count
FROM products p
JOIN categories c ON p.category_id = c.category_id
WHERE p.is_active = TRUE
ORDER BY p.rating DESC;

-- ── View: Order Summary ───────────────────────────────────────
CREATE OR REPLACE VIEW vw_order_summary AS
SELECT
    o.order_id,
    u.full_name      AS customer,
    o.status,
    o.final_amount,
    COUNT(oi.item_id) AS total_items,
    py.method        AS payment_method,
    py.status        AS payment_status,
    o.order_date
FROM orders o
JOIN users u        ON o.user_id    = u.user_id
JOIN order_items oi ON o.order_id   = oi.order_id
LEFT JOIN payments py ON o.order_id = py.order_id
GROUP BY o.order_id, u.full_name, o.status, o.final_amount,
         py.method, py.status, o.order_date;
