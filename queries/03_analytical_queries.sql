-- ============================================================
-- E-Commerce DB — Analytical Queries
-- Author: Ashmit Srivastava
-- ============================================================
USE ecommerce_db;

-- ── Q1: Top 5 Best-Selling Products (by revenue) ─────────────
-- Uses JOIN + GROUP BY + ORDER BY
SELECT
    p.product_id,
    p.name                          AS product_name,
    c.name                          AS category,
    SUM(oi.quantity)                AS units_sold,
    SUM(oi.subtotal)                AS total_revenue,
    ROUND(AVG(oi.unit_price), 2)    AS avg_selling_price
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
JOIN categories c ON p.category_id = c.category_id
JOIN orders o ON oi.order_id = o.order_id
WHERE o.status NOT IN ('CANCELLED', 'RETURNED')
GROUP BY p.product_id, p.name, c.name
ORDER BY total_revenue DESC
LIMIT 5;


-- ── Q2: Revenue by Category with % Contribution ──────────────
-- Uses Window Function: SUM() OVER()
SELECT
    c.name                              AS category,
    SUM(oi.subtotal)                    AS category_revenue,
    ROUND(
        SUM(oi.subtotal) * 100.0 /
        SUM(SUM(oi.subtotal)) OVER (),
    2)                                  AS revenue_pct,
    COUNT(DISTINCT oi.order_id)         AS total_orders
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
JOIN categories c ON p.category_id = c.category_id
JOIN orders o ON oi.order_id = o.order_id
WHERE o.status NOT IN ('CANCELLED', 'RETURNED')
GROUP BY c.category_id, c.name
ORDER BY category_revenue DESC;


-- ── Q3: Customer Lifetime Value (CLV) ────────────────────────
-- Uses multiple aggregations
SELECT
    u.user_id,
    u.full_name,
    u.email,
    COUNT(o.order_id)               AS total_orders,
    SUM(o.final_amount)             AS lifetime_value,
    ROUND(AVG(o.final_amount), 2)   AS avg_order_value,
    MAX(o.order_date)               AS last_order_date,
    DATEDIFF(NOW(), MAX(o.order_date)) AS days_since_last_order
FROM users u
LEFT JOIN orders o ON u.user_id = o.user_id
    AND o.status NOT IN ('CANCELLED', 'RETURNED')
GROUP BY u.user_id, u.full_name, u.email
ORDER BY lifetime_value DESC;


-- ── Q4: Monthly Revenue Trend ────────────────────────────────
-- Uses DATE functions + GROUP BY
SELECT
    DATE_FORMAT(order_date, '%Y-%m')    AS month,
    COUNT(order_id)                     AS total_orders,
    SUM(final_amount)                   AS revenue,
    ROUND(AVG(final_amount), 2)         AS avg_order_value,
    SUM(CASE WHEN status = 'CANCELLED' THEN 1 ELSE 0 END) AS cancellations
FROM orders
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY month;


-- ── Q5: Product Ranking within Each Category ─────────────────
-- Uses Window Function: RANK() OVER (PARTITION BY)
SELECT
    c.name                  AS category,
    p.name                  AS product,
    p.price,
    p.rating,
    SUM(oi.quantity)        AS units_sold,
    RANK() OVER (
        PARTITION BY c.category_id
        ORDER BY SUM(oi.quantity) DESC
    )                       AS rank_in_category
FROM products p
JOIN categories c ON p.category_id = c.category_id
LEFT JOIN order_items oi ON p.product_id = oi.product_id
LEFT JOIN orders o ON oi.order_id = o.order_id
    AND o.status NOT IN ('CANCELLED','RETURNED')
GROUP BY c.category_id, c.name, p.product_id, p.name, p.price, p.rating
ORDER BY c.name, rank_in_category;


-- ── Q6: Customers Who Have Never Ordered ─────────────────────
-- Uses LEFT JOIN + IS NULL (anti-join pattern)
SELECT
    u.user_id,
    u.full_name,
    u.email,
    u.created_at AS registered_on
FROM users u
LEFT JOIN orders o ON u.user_id = o.user_id
WHERE o.order_id IS NULL;


-- ── Q7: Running Total Revenue (Cumulative) ───────────────────
-- Uses SUM() OVER (ORDER BY) — running window
SELECT
    DATE_FORMAT(order_date, '%Y-%m-%d')  AS order_day,
    SUM(final_amount)                    AS daily_revenue,
    SUM(SUM(final_amount)) OVER (
        ORDER BY DATE(order_date)
    )                                    AS cumulative_revenue
FROM orders
WHERE status NOT IN ('CANCELLED','RETURNED')
GROUP BY DATE(order_date)
ORDER BY order_day;


-- ── Q8: Low Stock Alert (Products Below 50 Units) ────────────
SELECT
    p.product_id,
    p.name,
    c.name      AS category,
    p.stock_qty AS current_stock,
    CASE
        WHEN p.stock_qty = 0         THEN 'OUT OF STOCK'
        WHEN p.stock_qty < 20        THEN 'CRITICAL'
        WHEN p.stock_qty < 50        THEN 'LOW'
        ELSE 'OK'
    END         AS stock_status
FROM products p
JOIN categories c ON p.category_id = c.category_id
WHERE p.stock_qty < 50 AND p.is_active = TRUE
ORDER BY p.stock_qty ASC;


-- ── Q9: Average Rating vs Sales Correlation ──────────────────
-- Good for BI insights
SELECT
    p.product_id,
    p.name,
    p.rating,
    p.rating_count,
    COALESCE(SUM(oi.quantity), 0)       AS units_sold,
    COALESCE(SUM(oi.subtotal), 0)       AS revenue
FROM products p
LEFT JOIN order_items oi ON p.product_id = oi.product_id
LEFT JOIN orders o ON oi.order_id = o.order_id
    AND o.status NOT IN ('CANCELLED','RETURNED')
GROUP BY p.product_id, p.name, p.rating, p.rating_count
ORDER BY p.rating DESC, units_sold DESC;


-- ── Q10: Payment Method Breakdown ────────────────────────────
SELECT
    py.method,
    COUNT(*)                            AS transactions,
    SUM(py.amount)                      AS total_collected,
    ROUND(AVG(py.amount), 2)            AS avg_txn_value,
    SUM(CASE WHEN py.status = 'SUCCESS'  THEN 1 ELSE 0 END) AS successful,
    SUM(CASE WHEN py.status = 'FAILED'   THEN 1 ELSE 0 END) AS failed,
    SUM(CASE WHEN py.status = 'REFUNDED' THEN 1 ELSE 0 END) AS refunded
FROM payments py
GROUP BY py.method
ORDER BY total_collected DESC;
