-- ============================================================
--  Retail Sales Analysis - Database Schema
--  Four simple tables linked by IDs (a small "star" layout):
--
--    customers ----<  orders  >---- order_items >---- products
--
--  Read it as: a customer places orders; each order contains
--  one or more order_items; each item points to a product.
-- ============================================================

DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS customers;

-- People who buy things
CREATE TABLE customers (
    customer_id   INTEGER PRIMARY KEY,
    customer_name TEXT,
    city          TEXT,
    signup_date   TEXT          -- stored as YYYY-MM-DD
);

-- Things we sell
CREATE TABLE products (
    product_id   INTEGER PRIMARY KEY,
    product_name TEXT,
    category     TEXT,
    unit_price   REAL           -- price per single unit, in rupees
);

-- One row = one order placed by one customer on one date
CREATE TABLE orders (
    order_id    INTEGER PRIMARY KEY,
    customer_id INTEGER,
    order_date  TEXT,           -- stored as YYYY-MM-DD
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

-- One row = one product line inside an order (with a quantity)
CREATE TABLE order_items (
    order_item_id INTEGER PRIMARY KEY,
    order_id      INTEGER,
    product_id    INTEGER,
    quantity      INTEGER,
    FOREIGN KEY (order_id)   REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);
