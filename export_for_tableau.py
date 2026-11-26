import os
from urllib.parse import quote_plus
import pandas as pd
from sqlalchemy import create_engine

password = quote_plus("YOUR_PASSWORD_HERE")
engine = create_engine(f"mysql+pymysql://root:{password}@localhost:3306/olist_ecommerce")

output_dir = r"G:\project1\tableau_data"
os.makedirs(output_dir, exist_ok=True)

tables = ["customers", "orders", "order_items", "payments", "products", "reviews"]

for table in tables:
    df = pd.read_sql(f"SELECT * FROM {table}", engine)
    df.to_csv(os.path.join(output_dir, f"{table}.csv"), index=False)
    print(f"Exported {table}.csv ({len(df)} rows)")

print("Done! All 6 files are ready for Tableau.")
