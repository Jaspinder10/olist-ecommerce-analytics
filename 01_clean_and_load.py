import pandas as pd
from sqlalchemy import create_engine, URL

# 1. Connect to your MySQL database
connection_url = URL.create(
    "mysql+pymysql",
    username="olist_user",
    password="YOUR_PASSWORD_HERE",   
    host="localhost",
    port=3306,
    database="olist_ecommerce",              
)
engine = create_engine(connection_url)

print("Connected to MySQL. Loading CSV files...")

# 2. Load raw CSVs from the 'data' folder
customers = pd.read_csv("data/olist_customers_dataset.csv")
orders = pd.read_csv("data/olist_orders_dataset.csv")
order_items = pd.read_csv("data/olist_order_items_dataset.csv")
payments = pd.read_csv("data/olist_order_payments_dataset.csv")
reviews = pd.read_csv("data/olist_order_reviews_dataset.csv")
products = pd.read_csv("data/olist_products_dataset.csv")
translations = pd.read_csv("data/product_category_name_translation.csv")

# 3. Clean Customers: remove duplicates & fix city/state capitalization
customers = customers.drop_duplicates(subset=["customer_id"])
customers["customer_city"] = customers["customer_city"].str.strip().str.title()
customers["customer_state"] = customers["customer_state"].str.strip().str.upper()

# 4. Clean Orders: convert text to real dates & calculate delivery metrics
date_cols = [
    "order_purchase_timestamp",
    "order_approved_at",
    "order_delivered_carrier_date",
    "order_delivered_customer_date",
    "order_estimated_delivery_date",
]
for col in date_cols:
    orders[col] = pd.to_datetime(orders[col], errors="coerce")

# Calculate actual delivery days and how many days late (positive = late, negative = early)
orders["delivery_days"] = (orders["order_delivered_customer_date"] - orders["order_purchase_timestamp"]).dt.days
orders["days_late"] = (orders["order_delivered_customer_date"] - orders["order_estimated_delivery_date"]).dt.days

# Attach customer_unique_id to orders (needed to track repeat buyers later)
orders = orders.merge(customers[["customer_id", "customer_unique_id"]], on="customer_id", how="left")

# 5. Clean Reviews: keep only the latest review per order to avoid double-counting
reviews["review_creation_date"] = pd.to_datetime(reviews["review_creation_date"], errors="coerce")
reviews = reviews.sort_values("review_creation_date").drop_duplicates(subset=["order_id"], keep="last")

# 6. Clean Products: translate Portuguese category names to English
products = products.merge(translations, on="product_category_name", how="left")
products["product_category_name_english"] = products["product_category_name_english"].fillna("Unknown")

# 7. Upload all clean tables to MySQL (if_exists='replace' overwrites your old manual tables)
tables = {
    "customers": customers,
    "orders": orders,
    "order_items": order_items,
    "payments": payments,
    "reviews": reviews,
    "products": products,
}

for name, df in tables.items():
    print(f"Uploading {name} ({len(df)} rows)...")
    df.to_sql(name, con=engine, if_exists="replace", index=False)

print("Done! All clean tables are now in MySQL.")