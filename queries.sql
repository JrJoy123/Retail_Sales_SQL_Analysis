-- ================================================================
--  RETAIL SALES ANALYSIS  -  analysis queries
--  ----------------------------------------------------------------
--  Each block below answers ONE business question.
--  Run them one at a time in DB Browser for SQLite
--  (highlight a query and press the "Execute" play button).
--
--  Key idea used everywhere:
--    line revenue = order_items.quantity * products.unit_price
--  so most queries JOIN order_items to products to get a price,
--  then SUM() it up grouped by whatever we care about.
-- ================================================================


-- Q1. What is our total revenue overall?
-- Concept: JOIN + SUM (one single number).
SELECT
    SUM(oi.quantity * p.unit_price) AS total_revenue
FROM order_items oi
JOIN products p ON p.product_id = oi.product_id;


-- Q2. How does revenue trend month by month?
-- Concept: grouping by a slice of the date string (YYYY-MM).
-- substr(order_date,1,7) turns '2024-09-15' into '2024-09'.
SELECT
    substr(o.order_date, 1, 7)            AS month,
    SUM(oi.quantity * p.unit_price)       AS revenue,
    COUNT(DISTINCT o.order_id)            AS orders
FROM orders o
JOIN order_items oi ON oi.order_id   = o.order_id
JOIN products p     ON p.product_id  = oi.product_id
GROUP BY month
ORDER BY month;


-- Q3. Which 10 products bring in the most revenue?
-- Concept: GROUP BY a name, ORDER BY a total, LIMIT the list.
SELECT
    p.product_name,
    p.category,
    SUM(oi.quantity)                AS units_sold,
    SUM(oi.quantity * p.unit_price) AS revenue
FROM order_items oi
JOIN products p ON p.product_id = oi.product_id
GROUP BY p.product_name, p.category
ORDER BY revenue DESC
LIMIT 10;


-- Q4. Which product CATEGORY performs best?
SELECT
    p.category,
    SUM(oi.quantity * p.unit_price) AS revenue,
    SUM(oi.quantity)                AS units_sold
FROM order_items oi
JOIN products p ON p.product_id = oi.product_id
GROUP BY p.category
ORDER BY revenue DESC;


-- Q5. Who are our top 10 customers by total spend?
-- Concept: a 3-table join (customers -> orders -> items -> products).
SELECT
    c.customer_name,
    c.city,
    SUM(oi.quantity * p.unit_price) AS total_spent
FROM customers c
JOIN orders o       ON o.customer_id = c.customer_id
JOIN order_items oi ON oi.order_id   = o.order_id
JOIN products p     ON p.product_id  = oi.product_id
GROUP BY c.customer_id, c.customer_name, c.city
ORDER BY total_spent DESC
LIMIT 10;


-- Q6. Which cities generate the most revenue?
-- Concept: GROUP BY a customer attribute (city).
SELECT
    c.city,
    SUM(oi.quantity * p.unit_price) AS revenue,
    COUNT(DISTINCT c.customer_id)   AS customers
FROM customers c
JOIN orders o       ON o.customer_id = c.customer_id
JOIN order_items oi ON oi.order_id   = o.order_id
JOIN products p     ON p.product_id  = oi.product_id
WHERE c.city <> ''            -- skip blank cities (see data quality section)
GROUP BY c.city
ORDER BY revenue DESC;


-- Q7. What is our average order value (AOV)?
-- Concept: compute revenue per order first (a subquery), then average it.
SELECT
    ROUND(AVG(order_total), 2) AS avg_order_value
FROM (
    SELECT
        o.order_id,
        SUM(oi.quantity * p.unit_price) AS order_total
    FROM orders o
    JOIN order_items oi ON oi.order_id  = o.order_id
    JOIN products p     ON p.product_id = oi.product_id
    GROUP BY o.order_id
);


-- Q8. How many customers are REPEAT customers (more than one order)?
-- Concept: GROUP BY + HAVING to filter groups.
SELECT
    COUNT(*) AS repeat_customers
FROM (
    SELECT customer_id
    FROM orders
    GROUP BY customer_id
    HAVING COUNT(order_id) > 1
);


-- Q9. Which products have NEVER been ordered?
-- Concept: LEFT JOIN to find rows with no match on the other side.
SELECT
    p.product_name,
    p.category
FROM products p
LEFT JOIN order_items oi ON oi.product_id = p.product_id
WHERE oi.order_item_id IS NULL;


-- Q10. How many NEW customers signed up each month?
-- Concept: grouping by month, this time on signup_date.
SELECT
    substr(signup_date, 1, 7) AS signup_month,
    COUNT(*)                  AS new_customers
FROM customers
GROUP BY signup_month
ORDER BY signup_month;


-- ================================================================
--  DATA QUALITY CHECKS
--  Real datasets are messy. Before trusting any analysis, an
--  analyst checks for missing or invalid values. These queries
--  surface the problems hiding in this dataset.
-- ================================================================

-- Q11a. Order items with an invalid quantity (zero or negative).
SELECT order_item_id, order_id, product_id, quantity
FROM order_items
WHERE quantity <= 0;

-- Q11b. Customers with a missing city.
SELECT customer_id, customer_name
FROM customers
WHERE city = '' OR city IS NULL;

-- Q11c. Products with a missing category.
SELECT product_id, product_name
FROM products
WHERE category = '' OR category IS NULL;

-- Q11d. Orphan orders: orders that contain no items at all.
SELECT o.order_id, o.order_date
FROM orders o
LEFT JOIN order_items oi ON oi.order_id = o.order_id
WHERE oi.order_item_id IS NULL;
