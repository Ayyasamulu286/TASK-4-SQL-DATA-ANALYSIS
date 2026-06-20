/* ============================================================
   TASK 4 - SQL FOR DATA ANALYSIS
   Dataset : Olist E-commerce Database (SQLite)
   Author  : Ayyasamulu
   Tools   : SQLite3
   Covers  : SELECT/WHERE/ORDER BY/GROUP BY, JOINS (INNER/LEFT/RIGHT),
             Subqueries, Aggregate functions, Views, Indexes
   ============================================================ */


/* ------------------------------------------------------------
   0. EXPLORE THE SCHEMA
   ------------------------------------------------------------ */
SELECT name AS table_name
FROM sqlite_master
WHERE type = 'table'
ORDER BY name;


/* ============================================================
   SECTION A: SELECT, WHERE, ORDER BY, GROUP BY
   ============================================================ */

-- A1. Basic SELECT + WHERE: all delivered orders placed in 2018
SELECT order_id, customer_id, order_status, order_purchase_timestamp
FROM orders
WHERE order_status = 'delivered'
  AND order_purchase_timestamp >= '2018-01-01'
  AND order_purchase_timestamp <  '2019-01-01'
ORDER BY order_purchase_timestamp DESC
LIMIT 20;

-- A2. WHERE with multiple conditions: high-value order items
SELECT order_id, product_id, price, freight_value
FROM order_items
WHERE price > 500
  AND freight_value < 20
ORDER BY price DESC
LIMIT 20;

-- A3. GROUP BY + ORDER BY: number of orders per order status
SELECT order_status, COUNT(*) AS total_orders
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;

-- A4. GROUP BY + ORDER BY: top 10 Brazilian states by customer count
SELECT customer_state, COUNT(*) AS num_customers
FROM customers
GROUP BY customer_state
ORDER BY num_customers DESC
LIMIT 10;

-- A5. GROUP BY with HAVING: product categories with more than 1000 items sold
SELECT product_category_name, COUNT(*) AS items_sold
FROM products
WHERE product_category_name IS NOT NULL
GROUP BY product_category_name
HAVING COUNT(*) > 200
ORDER BY items_sold DESC;


/* ============================================================
   SECTION B: JOINS (INNER, LEFT, RIGHT)
   ============================================================ */

-- B1. INNER JOIN: orders with their customer's city/state
SELECT o.order_id, o.order_status, c.customer_city, c.customer_state
FROM orders o
INNER JOIN customers c ON o.customer_id = c.customer_id
LIMIT 20;

-- B2. INNER JOIN (3 tables): order items with English product category name
SELECT oi.order_id, p.product_id, t.product_category_name_english, oi.price
FROM order_items oi
INNER JOIN products p ON oi.product_id = p.product_id
INNER JOIN product_category_name_translation t
        ON p.product_category_name = t.product_category_name
LIMIT 20;

-- B3. LEFT JOIN: every order, with review score if one exists (NULL if not reviewed)
SELECT o.order_id, o.order_status, r.review_score
FROM orders o
LEFT JOIN order_reviews r ON o.order_id = r.order_id
ORDER BY o.order_purchase_timestamp DESC
LIMIT 20;

-- B4. LEFT JOIN: count orders that have NO review at all
SELECT COUNT(*) AS orders_without_review
FROM orders o
LEFT JOIN order_reviews r ON o.order_id = r.order_id
WHERE r.review_id IS NULL;

-- B5. RIGHT JOIN: every seller, with their order items (NULL if seller never sold anything)
-- (Using RIGHT JOIN to anchor on sellers, keeping all sellers even with no items)
SELECT s.seller_id, s.seller_city, s.seller_state, oi.order_id, oi.price
FROM order_items oi
RIGHT JOIN sellers s ON oi.seller_id = s.seller_id
ORDER BY s.seller_id
LIMIT 20;

-- B6. RIGHT JOIN: sellers who have never sold a single item
SELECT s.seller_id, s.seller_city, s.seller_state
FROM order_items oi
RIGHT JOIN sellers s ON oi.seller_id = s.seller_id
WHERE oi.order_id IS NULL;


/* ============================================================
   SECTION C: SUBQUERIES
   ============================================================ */

-- C1. Scalar subquery: orders priced above the overall average item price
SELECT order_id, product_id, price
FROM order_items
WHERE price > (SELECT AVG(price) FROM order_items)
ORDER BY price DESC
LIMIT 20;

-- C2. Subquery in FROM: average order value per customer, then filter top spenders
SELECT customer_id, total_spent
FROM (
    SELECT o.customer_id, SUM(oi.price + oi.freight_value) AS total_spent
    FROM orders o
    INNER JOIN order_items oi ON o.order_id = oi.order_id
    GROUP BY o.customer_id
) AS customer_totals
WHERE total_spent > 1000
ORDER BY total_spent DESC
LIMIT 20;

-- C3. Subquery used inside a JOIN: products priced above the average price
--     of their own category (category averages computed once in a derived table
--     for performance, instead of a row-by-row correlated subquery)
SELECT p.product_id, p.product_category_name, oi.price, cat_avg.avg_price
FROM order_items oi
INNER JOIN products p ON oi.product_id = p.product_id
INNER JOIN (
    SELECT p2.product_category_name AS category, AVG(oi2.price) AS avg_price
    FROM order_items oi2
    INNER JOIN products p2 ON oi2.product_id = p2.product_id
    GROUP BY p2.product_category_name
) AS cat_avg ON cat_avg.category = p.product_category_name
WHERE oi.price > cat_avg.avg_price
ORDER BY oi.price DESC
LIMIT 20;

-- C4. Subquery with IN: customers who paid via 'boleto' at least once
SELECT customer_id, customer_city, customer_state
FROM customers
WHERE customer_id IN (
    SELECT o.customer_id
    FROM orders o
    INNER JOIN order_payments pay ON o.order_id = pay.order_id
    WHERE pay.payment_type = 'boleto'
)
LIMIT 20;

-- C5. Subquery with NOT EXISTS: products that were never ordered
SELECT p.product_id, p.product_category_name
FROM products p
WHERE NOT EXISTS (
    SELECT 1 FROM order_items oi WHERE oi.product_id = p.product_id
)
LIMIT 20;


/* ============================================================
   SECTION D: AGGREGATE FUNCTIONS (SUM, AVG, COUNT, MIN, MAX)
   ============================================================ */

-- D1. Overall revenue and order stats
SELECT
    COUNT(DISTINCT order_id)      AS total_orders,
    SUM(price)                    AS total_product_revenue,
    SUM(freight_value)            AS total_freight_revenue,
    AVG(price)                    AS avg_item_price,
    MIN(price)                    AS cheapest_item,
    MAX(price)                    AS most_expensive_item
FROM order_items;

-- D2. Monthly revenue trend
SELECT
    strftime('%Y-%m', o.order_purchase_timestamp) AS year_month,
    SUM(oi.price)                                  AS monthly_revenue,
    COUNT(DISTINCT o.order_id)                     AS num_orders
FROM orders o
INNER JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY year_month
ORDER BY year_month;

-- D3. Average review score per product category (English name)
SELECT
    t.product_category_name_english AS category,
    ROUND(AVG(r.review_score), 2)   AS avg_review_score,
    COUNT(r.review_score)           AS num_reviews
FROM order_reviews r
INNER JOIN orders o          ON r.order_id = o.order_id
INNER JOIN order_items oi    ON o.order_id = oi.order_id
INNER JOIN products p        ON oi.product_id = p.product_id
INNER JOIN product_category_name_translation t
        ON p.product_category_name = t.product_category_name
GROUP BY category
HAVING COUNT(r.review_score) >= 30
ORDER BY avg_review_score DESC
LIMIT 15;

-- D4. Payment method usage and average installments
SELECT
    payment_type,
    COUNT(*)                       AS num_payments,
    SUM(payment_value)             AS total_value,
    ROUND(AVG(payment_installments), 2) AS avg_installments
FROM order_payments
GROUP BY payment_type
ORDER BY total_value DESC;

-- D5. Top 10 sellers by total revenue
SELECT
    s.seller_id,
    s.seller_city,
    s.seller_state,
    SUM(oi.price) AS total_revenue,
    COUNT(*)      AS items_sold
FROM order_items oi
INNER JOIN sellers s ON oi.seller_id = s.seller_id
GROUP BY s.seller_id
ORDER BY total_revenue DESC
LIMIT 10;


/* ============================================================
   SECTION E: VIEWS FOR ANALYSIS
   ============================================================ */

-- E1. View: a clean, ready-to-use order summary (joins + computed totals)
DROP VIEW IF EXISTS vw_order_summary;
CREATE VIEW vw_order_summary AS
SELECT
    o.order_id,
    o.customer_id,
    c.customer_state,
    o.order_status,
    o.order_purchase_timestamp,
    o.order_delivered_customer_date,
    o.order_estimated_delivery_date,
    SUM(oi.price)          AS items_total,
    SUM(oi.freight_value)  AS freight_total,
    SUM(oi.price + oi.freight_value) AS order_total
FROM orders o
INNER JOIN customers c    ON o.customer_id = c.customer_id
INNER JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY o.order_id;

-- Use the view
SELECT * FROM vw_order_summary
ORDER BY order_total DESC
LIMIT 10;

-- E2. View: seller performance (revenue, items sold, avg review score)
DROP VIEW IF EXISTS vw_seller_performance;
CREATE VIEW vw_seller_performance AS
SELECT
    s.seller_id,
    s.seller_city,
    s.seller_state,
    COUNT(DISTINCT oi.order_id)   AS num_orders,
    SUM(oi.price)                 AS total_revenue,
    ROUND(AVG(r.review_score), 2) AS avg_review_score
FROM sellers s
INNER JOIN order_items oi ON s.seller_id = oi.seller_id
INNER JOIN orders o       ON oi.order_id = o.order_id
LEFT JOIN order_reviews r ON o.order_id = r.order_id
GROUP BY s.seller_id;

-- Use the view: best-rated sellers with meaningful sales volume
SELECT * FROM vw_seller_performance
WHERE num_orders >= 20
ORDER BY avg_review_score DESC
LIMIT 10;

-- E3. View: monthly KPI dashboard
DROP VIEW IF EXISTS vw_monthly_kpis;
CREATE VIEW vw_monthly_kpis AS
SELECT
    strftime('%Y-%m', o.order_purchase_timestamp) AS year_month,
    COUNT(DISTINCT o.order_id)                     AS num_orders,
    SUM(oi.price)                                  AS revenue,
    ROUND(AVG(oi.price), 2)                        AS avg_item_price
FROM orders o
INNER JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY year_month;

SELECT * FROM vw_monthly_kpis ORDER BY year_month;


/* ============================================================
   SECTION F: OPTIMIZE QUERIES WITH INDEXES
   ============================================================ */

-- F1. Check existing indexes
SELECT name, tbl_name, sql
FROM sqlite_master
WHERE type = 'index'
ORDER BY tbl_name;

-- F2. Inspect the query plan BEFORE indexing (foreign-key columns are
--     not auto-indexed in SQLite, so joins/filters can do full scans)
EXPLAIN QUERY PLAN
SELECT o.order_id, c.customer_state
FROM orders o
INNER JOIN customers c ON o.customer_id = c.customer_id
WHERE c.customer_state = 'SP';

-- F3. Create indexes on frequently joined / filtered columns
CREATE INDEX IF NOT EXISTS idx_orders_customer_id      ON orders(customer_id);
CREATE INDEX IF NOT EXISTS idx_orders_status            ON orders(order_status);
CREATE INDEX IF NOT EXISTS idx_orders_purchase_ts       ON orders(order_purchase_timestamp);
CREATE INDEX IF NOT EXISTS idx_order_items_order_id     ON order_items(order_id);
CREATE INDEX IF NOT EXISTS idx_order_items_product_id   ON order_items(product_id);
CREATE INDEX IF NOT EXISTS idx_order_items_seller_id    ON order_items(seller_id);
CREATE INDEX IF NOT EXISTS idx_order_payments_order_id  ON order_payments(order_id);
CREATE INDEX IF NOT EXISTS idx_order_reviews_order_id   ON order_reviews(order_id);
CREATE INDEX IF NOT EXISTS idx_customers_state          ON customers(customer_state);
CREATE INDEX IF NOT EXISTS idx_products_category        ON products(product_category_name);

-- F4. Re-check the query plan AFTER indexing (should now use the index)
EXPLAIN QUERY PLAN
SELECT o.order_id, c.customer_state
FROM orders o
INNER JOIN customers c ON o.customer_id = c.customer_id
WHERE c.customer_state = 'SP';

-- F5. Another before/after-style check: filtering orders by status
EXPLAIN QUERY PLAN
SELECT order_id, order_purchase_timestamp
FROM orders
WHERE order_status = 'delivered'
ORDER BY order_purchase_timestamp DESC
LIMIT 50;

/* ============================================================
   END OF SCRIPT
   ============================================================ */
