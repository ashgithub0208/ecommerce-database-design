# 🛒 E-Commerce Database Design

> A production-grade relational database for an e-commerce platform — fully normalized (3NF), with complex analytical queries, stored procedures, triggers, and views.

![MySQL](https://img.shields.io/badge/MySQL-00000F?style=for-the-badge&logo=mysql&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-Advanced-4479A1?style=for-the-badge)
![Database Design](https://img.shields.io/badge/Database-Design-0F9D58?style=for-the-badge)

---

## 📌 Overview

Designed a complete relational database for a scalable e-commerce backend — from schema design to complex analytics and automated business logic. This project demonstrates real-world SQL skills that are directly applicable in backend engineering roles.

---

## 🗂️ Project Structure

```
ecommerce-database-design/
├── schema/
│   ├── 01_schema.sql           # All table definitions (3NF normalized)
│   └── 02_seed_data.sql        # Realistic sample data
├── queries/
│   └── 03_analytical_queries.sql  # 10 complex analytical queries
├── procedures/
│   └── 04_stored_procedures_triggers.sql  # 3 SPs + 3 triggers + 2 views
└── README.md
```

---

## 🗄️ Entity-Relationship Overview

```
USERS ──< ADDRESSES
USERS ──< ORDERS ──< ORDER_ITEMS >── PRODUCTS >── CATEGORIES
ORDERS ──< PAYMENTS
PRODUCTS ──< REVIEWS >── USERS
PRODUCTS ──< INVENTORY_LOG
```

### Tables (10)

| Table | Purpose |
|-------|---------|
| `users` | Customer accounts |
| `addresses` | Delivery addresses per user |
| `categories` | Self-referencing category tree |
| `products` | Product catalog with stock & rating |
| `inventory_log` | Stock change audit trail |
| `orders` | Order header with status lifecycle |
| `order_items` | Line items (computed subtotal) |
| `payments` | Payment method and status |
| `reviews` | Verified-buyer product reviews |
| `coupons` | Discount coupon management |

---

## 📊 Analytical Queries (10)

| # | Query | Concepts Used |
|---|-------|--------------|
| 1 | Top 5 best-selling products by revenue | JOIN, GROUP BY, ORDER BY |
| 2 | Revenue by category with % contribution | Window: `SUM() OVER()` |
| 3 | Customer Lifetime Value (CLV) | Multi-table JOIN, aggregation |
| 4 | Monthly revenue trend | `DATE_FORMAT`, GROUP BY month |
| 5 | Product ranking within category | `RANK() OVER (PARTITION BY)` |
| 6 | Customers who never ordered | Anti-join: LEFT JOIN + IS NULL |
| 7 | Running cumulative revenue | `SUM() OVER (ORDER BY)` |
| 8 | Low stock alert with severity | CASE WHEN, conditional logic |
| 9 | Rating vs sales correlation | LEFT JOIN, COALESCE |
| 10 | Payment method breakdown | Conditional aggregation |

---

## ⚙️ Stored Procedures & Triggers

**Stored Procedures:**
- `sp_place_order` — Creates a new order atomically
- `sp_add_order_item` — Validates stock, adds item, deducts inventory
- `sp_cancel_order` — Cancels order, restores stock, triggers refund

**Triggers:**
- `trg_update_product_rating` — Auto-recalculates rating after review insert
- `trg_prevent_negative_stock` — Raises error if stock goes below 0
- `trg_log_order_status` — Audit trail for every order status change

**Views:**
- `vw_active_products` — Active products with category info
- `vw_order_summary` — Full order summary with payment details

---

## 🚀 How to Run

```bash
# 1. Clone the repo
git clone https://github.com/ashgithub0208/ecommerce-database-design.git
cd ecommerce-database-design

# 2. Run schema + seed data
mysql -u root -p < schema/01_schema.sql
mysql -u root -p < schema/02_seed_data.sql

# 3. Load stored procedures & triggers
mysql -u root -p < procedures/04_stored_procedures_triggers.sql

# 4. Run analytical queries
mysql -u root -p ecommerce_db < queries/03_analytical_queries.sql
```

---

## 💡 Concepts Demonstrated

- **Schema Design**: 3NF normalization, foreign keys, indexes, CHECK constraints
- **Advanced SQL**: Window functions, CTEs, self-joins, anti-joins
- **Stored Procedures**: Transaction management, error handling, ROLLBACK
- **Triggers**: AFTER INSERT, BEFORE UPDATE, AFTER UPDATE
- **Views**: Reusable query abstractions
- **Performance**: Composite indexes on high-query columns

---

## 👤 Author

**Ashmit Srivastava** · [GitHub](https://github.com/ashgithub0208) · [LinkedIn](https://linkedin.com/in/ashmitsrivastava)
