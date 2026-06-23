"""
Sales Analytical Dashboard — Dataset Generator
Generates 10,000+ realistic sales records for BI analysis.
Indian market focus with realistic distributions.
"""

import pandas as pd
import numpy as np
import random
import os
from datetime import datetime, timedelta

# ─── Seed for reproducibility ───
np.random.seed(42)
random.seed(42)

# ─── Configuration ───
NUM_RECORDS = 12000
DATE_START = datetime(2022, 1, 1)
DATE_END = datetime(2026, 6, 15)

# ─── Regions, States, Cities ───
REGION_DATA = {
    "North": {
        "states": ["Delhi", "Uttar Pradesh", "Punjab", "Haryana", "Rajasthan"],
        "cities": {
            "Delhi": ["New Delhi", "Dwarka", "Rohini"],
            "Uttar Pradesh": ["Lucknow", "Noida", "Agra", "Varanasi", "Kanpur"],
            "Punjab": ["Chandigarh", "Ludhiana", "Amritsar"],
            "Haryana": ["Gurugram", "Faridabad", "Panipat"],
            "Rajasthan": ["Jaipur", "Udaipur", "Jodhpur"],
        },
    },
    "South": {
        "states": ["Karnataka", "Tamil Nadu", "Kerala", "Telangana", "Andhra Pradesh"],
        "cities": {
            "Karnataka": ["Bengaluru", "Mysuru", "Mangaluru"],
            "Tamil Nadu": ["Chennai", "Coimbatore", "Madurai"],
            "Kerala": ["Kochi", "Thiruvananthapuram", "Kozhikode"],
            "Telangana": ["Hyderabad", "Warangal", "Nizamabad"],
            "Andhra Pradesh": ["Visakhapatnam", "Vijayawada", "Tirupati"],
        },
    },
    "East": {
        "states": ["West Bengal", "Odisha", "Bihar", "Jharkhand"],
        "cities": {
            "West Bengal": ["Kolkata", "Howrah", "Durgapur"],
            "Odisha": ["Bhubaneswar", "Cuttack", "Rourkela"],
            "Bihar": ["Patna", "Gaya", "Muzaffarpur"],
            "Jharkhand": ["Ranchi", "Jamshedpur", "Dhanbad"],
        },
    },
    "West": {
        "states": ["Maharashtra", "Gujarat", "Goa"],
        "cities": {
            "Maharashtra": ["Mumbai", "Pune", "Nagpur", "Nashik", "Thane"],
            "Gujarat": ["Ahmedabad", "Surat", "Vadodara", "Rajkot"],
            "Goa": ["Panaji", "Margao"],
        },
    },
    "Central": {
        "states": ["Madhya Pradesh", "Chhattisgarh"],
        "cities": {
            "Madhya Pradesh": ["Bhopal", "Indore", "Jabalpur", "Gwalior"],
            "Chhattisgarh": ["Raipur", "Bilaspur", "Durg"],
        },
    },
    "Northeast": {
        "states": ["Assam", "Meghalaya", "Manipur"],
        "cities": {
            "Assam": ["Guwahati", "Dibrugarh", "Silchar"],
            "Meghalaya": ["Shillong", "Tura"],
            "Manipur": ["Imphal", "Thoubal"],
        },
    },
}

# Region weights (some regions have more sales)
REGION_WEIGHTS = {
    "North": 0.25,
    "South": 0.25,
    "West": 0.22,
    "East": 0.12,
    "Central": 0.10,
    "Northeast": 0.06,
}

# ─── Product Catalog ───
PRODUCT_CATALOG = {
    "Electronics": {
        "Smartphones": [
            ("Samsung Galaxy S24", 62999, 48000),
            ("iPhone 15", 79999, 62000),
            ("OnePlus 12", 54999, 42000),
            ("Xiaomi 14", 39999, 30000),
            ("Vivo X100", 49999, 38000),
        ],
        "Laptops": [
            ("Dell Inspiron 15", 55999, 43000),
            ("HP Pavilion x360", 64999, 50000),
            ("Lenovo IdeaPad Slim", 45999, 35000),
            ("ASUS VivoBook 15", 41999, 32000),
            ("MacBook Air M2", 99999, 78000),
        ],
        "Tablets": [
            ("iPad Air", 59999, 46000),
            ("Samsung Galaxy Tab S9", 49999, 38000),
            ("Lenovo Tab P12", 29999, 23000),
        ],
        "Accessories": [
            ("Boat Airdopes 441", 1499, 700),
            ("JBL Flip 6 Speaker", 8999, 5500),
            ("Sony WH-1000XM5", 24999, 18000),
            ("Apple AirPods Pro", 21999, 16000),
            ("Logitech MX Master 3S", 8999, 5800),
        ],
    },
    "Fashion": {
        "Men's Clothing": [
            ("Allen Solly Formal Shirt", 1499, 750),
            ("Levi's 511 Slim Jeans", 2999, 1500),
            ("Peter England Blazer", 4999, 2500),
            ("US Polo T-Shirt", 999, 450),
        ],
        "Women's Clothing": [
            ("Biba Anarkali Kurta", 1999, 900),
            ("W Palazzo Pants", 1299, 600),
            ("AND Formal Dress", 3499, 1700),
            ("Global Desi Tunic", 1599, 750),
        ],
        "Footwear": [
            ("Nike Air Max 270", 11999, 7500),
            ("Adidas Ultraboost", 14999, 9500),
            ("Puma RS-X", 7999, 4800),
            ("Bata Formal Shoes", 2499, 1200),
        ],
    },
    "Home & Kitchen": {
        "Appliances": [
            ("Prestige Induction Cooktop", 2999, 1800),
            ("Philips Air Fryer", 7999, 5200),
            ("Bajaj Mixer Grinder", 3499, 2100),
            ("Kent RO Water Purifier", 15999, 10500),
        ],
        "Furniture": [
            ("Nilkamal Office Chair", 8999, 5500),
            ("Wakefit Mattress Queen", 12999, 8000),
            ("Urban Ladder Bookshelf", 6999, 4200),
            ("Godrej Almirah", 18999, 13000),
        ],
        "Kitchenware": [
            ("Borosil Lunch Box Set", 799, 400),
            ("Prestige Pressure Cooker", 2499, 1500),
            ("Milton Water Bottle", 499, 220),
        ],
    },
    "Books & Stationery": {
        "Books": [
            ("Atomic Habits", 499, 200),
            ("Rich Dad Poor Dad", 399, 160),
            ("The Psychology of Money", 349, 140),
            ("Ikigai", 299, 120),
        ],
        "Stationery": [
            ("Parker Pen Set", 999, 500),
            ("Classmate Notebook Pack", 299, 150),
            ("Faber-Castell Color Set", 599, 280),
        ],
    },
    "Sports & Fitness": {
        "Gym Equipment": [
            ("Powermax Treadmill", 29999, 20000),
            ("Cockatoo Dumbbell Set", 4999, 3000),
            ("Kore PVC Gym Kit", 2999, 1800),
        ],
        "Sports Gear": [
            ("SG Cricket Bat", 3999, 2400),
            ("Yonex Badminton Racket", 2499, 1500),
            ("Nivia Football", 999, 550),
            ("Cosco Basketball", 1299, 750),
        ],
    },
    "Beauty & Health": {
        "Skincare": [
            ("Mamaearth Face Wash", 349, 150),
            ("Biotique Sunscreen SPF50", 299, 130),
            ("Plum Green Tea Serum", 549, 250),
        ],
        "Haircare": [
            ("L'Oreal Shampoo 1L", 699, 350),
            ("Dove Conditioner", 449, 200),
            ("Tresemme Hair Serum", 399, 180),
        ],
        "Health Devices": [
            ("Omron BP Monitor", 2499, 1600),
            ("Dr. Morepen Glucometer", 999, 550),
            ("Accu-Chek Test Strips", 799, 450),
        ],
    },
}

# ─── Customer segments ───
CUSTOMER_SEGMENTS = ["Consumer", "Corporate", "Home Office", "Small Business"]
SEGMENT_WEIGHTS = [0.45, 0.25, 0.15, 0.15]

# ─── Payment modes ───
PAYMENT_MODES = ["Credit Card", "Debit Card", "UPI", "Cash", "Net Banking", "EMI"]
PAYMENT_WEIGHTS = [0.20, 0.18, 0.30, 0.10, 0.12, 0.10]

# ─── Sales Representatives ───
SALES_REPS = [
    "Arjun Sharma", "Priya Patel", "Rahul Verma", "Sneha Iyer",
    "Vikram Singh", "Ananya Gupta", "Karthik Nair", "Deepika Reddy",
    "Aditya Joshi", "Meera Krishnan", "Rohan Das", "Shruti Mehta",
    "Nikhil Agarwal", "Pooja Srinivasan", "Suresh Menon", "Kavita Rao",
    "Amit Deshmukh", "Ritu Bansal", "Sanjay Pillai", "Divya Chauhan",
    "Manish Kulkarni", "Nandini Bhat", "Rajesh Tiwari", "Isha Malhotra",
    "Varun Saxena", "Swati Pandey", "Gaurav Mishra", "Pallavi Jain",
    "Abhishek Dubey", "Tanvi Kapoor",
]

# ─── First/Last names for customers ───
FIRST_NAMES = [
    "Aarav", "Aditi", "Aishwarya", "Akash", "Amit", "Ananya", "Anil", "Ankita",
    "Arjun", "Bhavya", "Chandra", "Deepak", "Divya", "Gaurav", "Hari", "Ishaan",
    "Jaya", "Karan", "Kavya", "Lakshmi", "Manish", "Meera", "Mohit", "Nandini",
    "Neha", "Nikhil", "Pallavi", "Priya", "Rahul", "Rajesh", "Ravi", "Ritu",
    "Rohit", "Sakshi", "Sandeep", "Shreya", "Siddharth", "Sneha", "Suresh",
    "Tanvi", "Varun", "Vikram", "Vinay", "Vivek", "Yash", "Zara",
]
LAST_NAMES = [
    "Agarwal", "Bansal", "Bhat", "Chauhan", "Das", "Deshmukh", "Dubey",
    "Gupta", "Iyer", "Jain", "Joshi", "Kapoor", "Khan", "Kulkarni",
    "Kumar", "Malhotra", "Mehta", "Menon", "Mishra", "Nair", "Pandey",
    "Patel", "Pillai", "Rao", "Reddy", "Saxena", "Sharma", "Singh",
    "Srinivasan", "Tiwari", "Verma",
]


def generate_customers(n=500):
    """Generate unique customers."""
    customers = []
    used_names = set()
    cid = 1
    while len(customers) < n:
        fname = random.choice(FIRST_NAMES)
        lname = random.choice(LAST_NAMES)
        full_name = f"{fname} {lname}"
        if full_name not in used_names:
            used_names.add(full_name)
            segment = random.choices(CUSTOMER_SEGMENTS, weights=SEGMENT_WEIGHTS, k=1)[0]
            customers.append({
                "Customer ID": f"CUST-{cid:04d}",
                "Customer Name": full_name,
                "Customer Segment": segment,
            })
            cid += 1
    return customers


def generate_dates(n):
    """Generate realistic order dates with seasonal patterns."""
    total_days = (DATE_END - DATE_START).days
    dates = []
    for _ in range(n):
        day_offset = random.randint(0, total_days)
        d = DATE_START + timedelta(days=day_offset)
        # Boost Q4 (festival season) and Q1 (new year sales)
        month = d.month
        if month in [10, 11, 12]:  # Diwali, Christmas
            if random.random() < 0.7:
                dates.append(d)
            else:
                day_offset = random.randint(0, total_days)
                dates.append(DATE_START + timedelta(days=day_offset))
        else:
            dates.append(d)
    return dates


def pick_location():
    """Pick a region, state, city based on weights."""
    regions = list(REGION_WEIGHTS.keys())
    weights = list(REGION_WEIGHTS.values())
    region = random.choices(regions, weights=weights, k=1)[0]
    state = random.choice(REGION_DATA[region]["states"])
    city = random.choice(REGION_DATA[region]["cities"][state])
    return region, state, city


def pick_product():
    """Pick a random product from catalog."""
    category = random.choice(list(PRODUCT_CATALOG.keys()))
    subcategory = random.choice(list(PRODUCT_CATALOG[category].keys()))
    product = random.choice(PRODUCT_CATALOG[category][subcategory])
    return category, subcategory, product


def generate_dataset():
    """Generate the complete sales dataset."""
    print("🔄 Generating customers...")
    customers = generate_customers(500)

    print("🔄 Generating order dates...")
    dates = generate_dates(NUM_RECORDS)

    print("🔄 Building records...")
    records = []
    product_id_map = {}
    pid_counter = 1

    for i in range(NUM_RECORDS):
        order_id = f"ORD-{10001 + i}"
        order_date = dates[i]
        customer = random.choice(customers)
        category, subcategory, (prod_name, unit_price, cost) = pick_product()

        # Assign consistent product IDs
        if prod_name not in product_id_map:
            product_id_map[prod_name] = f"PROD-{pid_counter:04d}"
            pid_counter += 1
        product_id = product_id_map[prod_name]

        # Quantity varies by category
        if category in ["Electronics"]:
            quantity = random.choices([1, 2, 3], weights=[0.7, 0.2, 0.1], k=1)[0]
        elif category in ["Books & Stationery", "Beauty & Health"]:
            quantity = random.choices([1, 2, 3, 4, 5], weights=[0.3, 0.3, 0.2, 0.1, 0.1], k=1)[0]
        else:
            quantity = random.choices([1, 2, 3], weights=[0.5, 0.3, 0.2], k=1)[0]

        # Add slight price variation (±5%)
        price_var = random.uniform(0.95, 1.05)
        actual_price = round(unit_price * price_var, 2)
        actual_cost = round(cost * price_var, 2)

        revenue = round(actual_price * quantity, 2)
        total_cost = round(actual_cost * quantity, 2)
        profit = round(revenue - total_cost, 2)

        region, state, city = pick_location()
        sales_rep = random.choice(SALES_REPS)
        payment_mode = random.choices(PAYMENT_MODES, weights=PAYMENT_WEIGHTS, k=1)[0]

        records.append({
            "Order ID": order_id,
            "Order Date": order_date.strftime("%Y-%m-%d"),
            "Customer ID": customer["Customer ID"],
            "Customer Name": customer["Customer Name"],
            "Product ID": product_id,
            "Product Name": prod_name,
            "Category": category,
            "Sub-Category": subcategory,
            "Quantity": quantity,
            "Unit Price": actual_price,
            "Revenue": revenue,
            "Cost": total_cost,
            "Profit": profit,
            "Region": region,
            "State": state,
            "City": city,
            "Sales Representative": sales_rep,
            "Customer Segment": customer["Customer Segment"],
            "Payment Mode": payment_mode,
        })

    # Inject ~2% missing values and ~1% duplicates for cleaning exercise
    print("🔄 Injecting data quality issues for cleaning exercise...")
    df = pd.DataFrame(records)

    # Add some missing values
    num_missing = int(len(df) * 0.02)
    for col in ["Customer Name", "City", "Payment Mode", "Sales Representative"]:
        missing_idx = np.random.choice(df.index, size=num_missing // 4, replace=False)
        df.loc[missing_idx, col] = np.nan

    # Add ~50 duplicate rows
    dup_idx = np.random.choice(df.index, size=50, replace=False)
    duplicates = df.loc[dup_idx].copy()
    df = pd.concat([df, duplicates], ignore_index=True)

    # Add some inconsistent text casing
    inconsistent_idx = np.random.choice(df.index, size=100, replace=False)
    df.loc[inconsistent_idx[:50], "Category"] = df.loc[inconsistent_idx[:50], "Category"].str.upper()
    df.loc[inconsistent_idx[50:], "Region"] = df.loc[inconsistent_idx[50:], "Region"].str.lower()

    # Shuffle
    df = df.sample(frac=1, random_state=42).reset_index(drop=True)

    return df


def main():
    df = generate_dataset()

    # Create data directory
    data_dir = os.path.join(os.path.dirname(os.path.dirname(__file__)), "data")
    os.makedirs(data_dir, exist_ok=True)

    csv_path = os.path.join(data_dir, "sales_data.csv")
    xlsx_path = os.path.join(data_dir, "sales_data.xlsx")

    print(f"💾 Saving CSV to {csv_path}...")
    df.to_csv(csv_path, index=False)

    print(f"💾 Saving Excel to {xlsx_path}...")
    df.to_excel(xlsx_path, index=False, sheet_name="Sales Data")

    # Print summary
    print(f"\n✅ Dataset generated successfully!")
    print(f"   Total records: {len(df):,}")
    print(f"   Columns: {len(df.columns)}")
    print(f"   Date range: {df['Order Date'].min()} to {df['Order Date'].max()}")
    print(f"   Unique customers: {df['Customer ID'].nunique()}")
    print(f"   Unique products: {df['Product ID'].nunique()}")
    print(f"   Categories: {df['Category'].nunique()}")
    print(f"   Regions: {df['Region'].nunique()}")
    print(f"   Missing values: {df.isnull().sum().sum()}")
    print(f"   Revenue range: ₹{df['Revenue'].min():,.2f} - ₹{df['Revenue'].max():,.2f}")
    print(f"   Total Revenue: ₹{df['Revenue'].sum():,.2f}")


if __name__ == "__main__":
    main()
