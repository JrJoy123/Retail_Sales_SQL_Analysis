# Retail Sales Analysis with SQL

Analysing an online store's sales data using SQL to answer real business
questions — total revenue, monthly trends, best-selling products, top
customers, and data-quality issues.

**Skills:** SQL (SQLite / MySQL-style) · joins · aggregation · grouping ·
data-quality checks · turning data into business insight.

---

## What this project does

A small online retailer wants to understand its sales. Using a database of
**200 customers, 26 products, 430 orders and ~1,090 order lines**, I wrote a
set of SQL queries that answer the questions a business actually asks:

- How much money are we making, and is it growing?
- What sells best, and where are our customers?
- Who are our most valuable customers?
- Is our data clean enough to trust?

Everything is done with core SQL — `SELECT`, `JOIN`, `WHERE`, `GROUP BY`,
`ORDER BY`, `HAVING`, and aggregate functions like `SUM()`, `COUNT()`,
and `AVG()`. No advanced features, so every query is easy to read and explain.

---

## The data

Four tables, linked by ID columns:

```
customers ──< orders ──< order_items >── products
```

Read that as: **a customer places orders → each order contains one or more
order_items → each item points to a product.**

| Table | What each row is | Key columns |
|-------|------------------|-------------|
| `customers`   | one customer        | customer_id, customer_name, city, signup_date |
| `products`    | one product we sell | product_id, product_name, category, unit_price |
| `orders`      | one order on one date | order_id, customer_id, order_date |
| `order_items` | one product line inside an order | order_id, product_id, quantity |

**Where does revenue come from?** There's no "revenue" column — that's
intentional and realistic. Revenue is calculated:

```
line revenue = order_items.quantity × products.unit_price
```

So most queries join `order_items` to `products` to get a price, then
`SUM()` it up. Working this out yourself (instead of reading a ready-made
column) is exactly what an analyst does.

---

## How to run it (Windows, no command line needed)

1. Download and install **DB Browser for SQLite** (free): https://sqlitebrowser.org
2. Open the app → **Open Database** → choose `retail_sales.db` from this folder.
3. Go to the **Execute SQL** tab.
4. Open `queries.sql`, copy a query into the box, and click the **▶ Execute** button.
5. Results appear in the grid below. That's it.

> Want to rebuild the database from scratch? Run `python generate_data.py`.
> It reads `schema.sql`, generates the data, and produces `retail_sales.db`
> plus the CSV files in `data/`. (Optional — the `.db` is already included.)

---

## The questions, and what I found

All queries live in `queries.sql`, each with comments explaining the SQL.
Headline results from this dataset:

| # | Question | Finding |
|---|----------|---------|
| Q1 | Total revenue | **₹16.6 lakh** across all orders |
| Q2 | Monthly revenue trend | Grows from ~₹54k (Apr) toward ~₹140k+ in later months |
| Q3 | Top products | **Bluetooth Speaker** and **Webcam HD** lead by revenue |
| Q4 | Best category | **Electronics** dominates (~47% of revenue) |
| Q5 | Top customers | A handful of customers drive an outsized share of spend |
| Q6 | Best cities | **Bengaluru** and **Kolkata** generate the most revenue |
| Q7 | Average order value | **~₹3,860** per order |
| Q8 | Repeat customers | **124** customers ordered more than once |
| Q9 | Never-ordered products | "Discontinued Phone Case" has never sold |
| Q10 | New signups per month | Signup volume by month |

### Data quality checks (Q11)
Before trusting any of the above, I checked the data for problems — and
found some:
- **Invalid quantities**: order items with quantity `0` and `-2`.
- **Missing cities**: 3 customers have a blank city.
- **Missing category**: 1 product ("Mystery Gift Card") has no category.
- **Orphan order**: 1 order contains no items at all.

Finding and reporting these *before* doing analysis is a core analyst habit —
bad rows quietly distort totals if you don't catch them.

---

## What I practised

- Writing **multi-table JOINs** to combine related data.
- **Aggregating** with `SUM`, `COUNT`, `AVG` and `GROUP BY`.
- Filtering groups with **`HAVING`** (e.g. repeat customers).
- Using **`LEFT JOIN ... IS NULL`** to find missing matches (never-ordered
  products, orphan orders).
- Running **data-quality checks** before trusting results.
- Translating raw query output into **plain-English business insight**.

---

## Files

```
retail-sales-sql-analysis/
├── README.md          ← you are here
├── schema.sql         ← the four table definitions
├── queries.sql        ← 12 business questions, fully commented
├── generate_data.py   ← rebuilds the database (optional)
├── retail_sales.db    ← ready-to-open SQLite database
└── data/              ← the same data as CSV files
    ├── customers.csv
    ├── products.csv
    ├── orders.csv
    └── order_items.csv
```
