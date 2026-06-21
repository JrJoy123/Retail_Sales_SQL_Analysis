"""
Generates a small, realistic retail dataset and loads it into SQLite.
Run: python generate_data.py
Produces: data/*.csv and retail_sales.db
Deterministic (seeded) so the numbers are stable.
"""
import csv, sqlite3, random, os
from datetime import date, timedelta

random.seed(42)
HERE = os.path.dirname(os.path.abspath(__file__))
DATA = os.path.join(HERE, "data")
os.makedirs(DATA, exist_ok=True)

# ---------------------------------------------------------------- reference data
cities = ["Delhi", "Mumbai", "Bengaluru", "Pune", "Hyderabad", "Chennai",
          "Kolkata", "Jaipur", "Ahmedabad", "Dehradun"]

categories = {
    "Electronics": [("Wireless Mouse", 799), ("USB-C Charger", 1299), ("Bluetooth Speaker", 2499),
                    ("Laptop Stand", 1499), ("Webcam HD", 1999), ("Power Bank", 1599)],
    "Home & Kitchen": [("Ceramic Mug Set", 699), ("Steel Water Bottle", 549), ("LED Desk Lamp", 1199),
                       ("Storage Box", 399), ("Non-stick Pan", 1299)],
    "Books": [("Python Basics", 499), ("Data Analytics 101", 650), ("SQL Cookbook", 720),
              ("Clean Code", 850), ("Atomic Habits", 450)],
    "Stationery": [("Notebook Pack", 299), ("Gel Pen Set", 199), ("Sticky Notes", 149),
                   ("Highlighter Set", 249)],
    "Fitness": [("Yoga Mat", 999), ("Resistance Band", 599), ("Dumbbell 5kg", 1299),
                ("Skipping Rope", 299)],
}

# ---------------------------------------------------------------- products
products = []
pid = 1
for cat, items in categories.items():
    for name, price in items:
        products.append({"product_id": pid, "product_name": name, "category": cat, "unit_price": price})
        pid += 1
# Intentional data-quality issue: one product with a missing category (for the DQ checks section)
products.append({"product_id": pid, "product_name": "Mystery Gift Card", "category": "", "unit_price": 500})
pid += 1
# Number of products that customers are allowed to order from.
# Anything added AFTER this line will never appear in an order (used by Q9).
N_ORDERABLE = len(products)
# A discontinued product that was never ordered (so the "never ordered" query finds it)
products.append({"product_id": pid, "product_name": "Discontinued Phone Case", "category": "Electronics", "unit_price": 299})
N_PRODUCTS = len(products)

# ---------------------------------------------------------------- customers
first = ["Aarav","Vivaan","Aditya","Diya","Ananya","Ishaan","Saanvi","Kabir","Myra","Reyansh",
         "Anika","Vihaan","Aadhya","Arjun","Pari","Sai","Riya","Dhruv","Kiara","Aryan",
         "Naina","Krishna","Ira","Rohan","Tara","Yash","Zoya","Veer","Mira","Neel"]
last = ["Sharma","Verma","Singh","Gupta","Patel","Reddy","Nair","Iyer","Das","Mehta","Kapoor","Joshi"]

customers = []
start = date(2024, 1, 1)
for cid in range(1, 201):  # 200 customers
    name = f"{random.choice(first)} {random.choice(last)}"
    city = random.choice(cities)
    # Intentional DQ issue: a few customers have a missing city
    if cid in (37, 88, 142):
        city = ""
    signup = start + timedelta(days=random.randint(0, 300))
    customers.append({"customer_id": cid, "customer_name": name, "city": city,
                      "signup_date": signup.isoformat()})

# ---------------------------------------------------------------- orders + items
orders, items = [], []
order_id = 1
item_id = 1
order_start = date(2024, 4, 1)
DAYS = 450  # ~15 months so monthly trends are visible

# Give each customer a random number of orders (some 0 -> not every customer buys)
for c in customers:
    n_orders = random.choices([0, 1, 2, 3, 4, 5], weights=[12, 30, 25, 18, 10, 5])[0]
    for _ in range(n_orders):
        odate = order_start + timedelta(days=random.randint(0, DAYS))
        orders.append({"order_id": order_id, "customer_id": c["customer_id"],
                       "order_date": odate.isoformat()})
        # 1-4 line items per order
        chosen = random.sample(range(1, N_ORDERABLE + 1), random.randint(1, 4))
        for prod in chosen:
            qty = random.choices([1, 2, 3, 4], weights=[55, 25, 13, 7])[0]
            items.append({"order_item_id": item_id, "order_id": order_id,
                          "product_id": prod, "quantity": qty})
            item_id += 1
        order_id += 1

# Intentional DQ issues for the data-quality section:
# 1) an order item with quantity 0
items.append({"order_item_id": item_id, "order_id": orders[10]["order_id"],
              "product_id": 5, "quantity": 0}); item_id += 1
# 2) an order item with a negative quantity
items.append({"order_item_id": item_id, "order_id": orders[20]["order_id"],
              "product_id": 8, "quantity": -2}); item_id += 1
# 3) an order with no items at all (orphan order)
orders.append({"order_id": order_id, "customer_id": 5, "order_date": "2024-09-15"}); order_id += 1

# ---------------------------------------------------------------- write CSVs
def write_csv(fname, rows, fields):
    with open(os.path.join(DATA, fname), "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=fields)
        w.writeheader()
        w.writerows(rows)

write_csv("customers.csv", customers, ["customer_id","customer_name","city","signup_date"])
write_csv("products.csv", products, ["product_id","product_name","category","unit_price"])
write_csv("orders.csv", orders, ["order_id","customer_id","order_date"])
write_csv("order_items.csv", items, ["order_item_id","order_id","product_id","quantity"])

# ---------------------------------------------------------------- build SQLite db
db_path = os.path.join(HERE, "retail_sales.db")
if os.path.exists(db_path):
    os.remove(db_path)
con = sqlite3.connect(db_path)
cur = con.cursor()
with open(os.path.join(HERE, "schema.sql")) as f:
    cur.executescript(f.read())

cur.executemany("INSERT INTO customers VALUES (?,?,?,?)",
                [(c["customer_id"],c["customer_name"],c["city"],c["signup_date"]) for c in customers])
cur.executemany("INSERT INTO products VALUES (?,?,?,?)",
                [(p["product_id"],p["product_name"],p["category"],p["unit_price"]) for p in products])
cur.executemany("INSERT INTO orders VALUES (?,?,?)",
                [(o["order_id"],o["customer_id"],o["order_date"]) for o in orders])
cur.executemany("INSERT INTO order_items VALUES (?,?,?,?)",
                [(i["order_item_id"],i["order_id"],i["product_id"],i["quantity"]) for i in items])
con.commit()

print(f"customers: {len(customers)}, products: {len(products)}, orders: {len(orders)}, items: {len(items)}")
con.close()
