from pathlib import Path
import time
import pandas as pd
import mysql.connector


# ============================================================
# 1. CONFIGURATION
# ============================================================

# Folder containing all Olist CSV files
RAW_DATA_PATH = Path(
    r"C:\Users\anton\OneDrive\Desktop\New begining\DE Project\raw_data"
)

# MySQL connection details
MYSQL_HOST = "localhost"
MYSQL_USER = "root"
MYSQL_PASSWORD = "mypassword"
MYSQL_DATABASE = "raw_data_python"

# Number of rows processed by Pandas at a time
CHUNK_SIZE = 10_000


# ============================================================
# 2. TABLE CONFIGURATION
# ============================================================

#Creating a nested dictionary to hold file, table and column name.

TABLE_CONFIG = {

    # --------------------------------------------------------
    # CUSTOMERS
    # --------------------------------------------------------

    "olist_customers_dataset.csv": {
        "table": "olist_customers",
        "columns": [
            "customer_id",
            "customer_unique_id",
            "customer_zip_code_prefix",
            "customer_city",
            "customer_state"
        ]
    },


    # --------------------------------------------------------
    # GEOLOCATION
    # --------------------------------------------------------

    "olist_geolocation_dataset.csv": {
        "table": "olist_geolocation",
        "columns": [
            "geolocation_zip_code_prefix",
            "geolocation_lat",
            "geolocation_lng",
            "geolocation_city",
            "geolocation_state"
        ]
    },


    # --------------------------------------------------------
    # ORDER ITEMS
    # --------------------------------------------------------

    "olist_order_items_dataset.csv": {
        "table": "olist_order_items",
        "columns": [
            "order_id",
            "order_item_id",
            "product_id",
            "seller_id",
            "shipping_limit_date",
            "price",
            "freight_value"
        ]
    },


    # --------------------------------------------------------
    # ORDER PAYMENTS
    # --------------------------------------------------------

    "olist_order_payments_dataset.csv": {
        "table": "olist_order_payments",
        "columns": [
            "order_id",
            "payment_sequential",
            "payment_type",
            "payment_installments",
            "payment_value"
        ]
    },


    # --------------------------------------------------------
    # ORDER REVIEWS
    # --------------------------------------------------------

    "olist_order_reviews_dataset.csv": {
        "table": "olist_order_reviews",
        "columns": [
            "review_id",
            "order_id",
            "review_score",
            "review_comment_title",
            "review_comment_message",
            "review_creation_date",
            "review_answer_timestamp"
        ]
    },


    # --------------------------------------------------------
    # ORDERS
    # --------------------------------------------------------

    "olist_orders_dataset.csv": {
        "table": "olist_orders",
        "columns": [
            "order_id",
            "customer_id",
            "order_status",
            "order_purchase_timestamp",
            "order_approved_at",
            "order_delivered_carrier_date",
            "order_delivered_customer_date",
            "order_estimated_delivery_date"
        ]
    },


    # --------------------------------------------------------
    # PRODUCTS
    # --------------------------------------------------------

    "olist_products_dataset.csv": {
        "table": "olist_products",
        "columns": [
            "product_id",
            "product_category_name",
            "product_name_lenght",
            "product_description_lenght",
            "product_photos_qty",
            "product_weight_g",
            "product_length_cm",
            "product_height_cm",
            "product_width_cm"
        ]
    },


    # --------------------------------------------------------
    # SELLERS
    # --------------------------------------------------------

    "olist_sellers_dataset.csv": {
        "table": "olist_sellers",
        "columns": [
            "seller_id",
            "seller_zip_code_prefix",
            "seller_city",
            "seller_state"
        ]
    },


    # --------------------------------------------------------
    # CATEGORY TRANSLATION
    # --------------------------------------------------------

    "product_category_name_translation.csv": {
        "table": "product_category_name_translation",
        "columns": [
            "product_category_name",
            "product_category_name_english"
        ]
    }
}


# ============================================================
# 3. CONNECT TO MYSQL
# ============================================================

print("=" * 70)
print("CONNECTING TO MYSQL")
print("=" * 70)

connection = mysql.connector.connect(
    host=MYSQL_HOST,
    user=MYSQL_USER,
    password=MYSQL_PASSWORD,
    database=MYSQL_DATABASE
)

cursor = connection.cursor()

print("Successfully connected to MySQL.")
print(f"Database: {MYSQL_DATABASE}")


# ============================================================
# 4. TRUNCATE ALL TABLES
# ============================================================

print("\n" + "=" * 70)
print("TRUNCATING TABLES")
print("=" * 70)

# Get the table names from TABLE_CONFIG
table_names = [
    config["table"]
    for config in TABLE_CONFIG.values()
]

# Disable foreign key checks temporarily.
# This makes the script safer if foreign keys are added later.
cursor.execute("SET FOREIGN_KEY_CHECKS = 0")

for table_name in table_names:

    print(f"Truncating: {table_name}")

    cursor.execute(
        f"TRUNCATE TABLE {table_name}"
    )

connection.commit()

# Turn foreign key checks back on
cursor.execute("SET FOREIGN_KEY_CHECKS = 1")

print("All tables truncated successfully.")


# ============================================================
# 5. FUNCTION TO INGEST ONE CSV FILE
# ============================================================

def ingest_csv_to_mysql(file_name, table_name, columns):

    file_path = RAW_DATA_PATH / file_name

    print("\n" + "=" * 70)
    print(f"STARTING INGESTION")
    print("=" * 70)
    print(f"Source file : {file_name}")
    print(f"Target table: {table_name}")
    print("=" * 70)

    # Check whether the file exists
    if not file_path.exists():

        raise FileNotFoundError(
            f"CSV file not found: {file_path}"
        )

    start_time = time.time()

    total_rows = 0
    chunk_number = 0

    # --------------------------------------------------------
    # Create INSERT statement
    # --------------------------------------------------------

    column_list = ", ".join(columns)

    placeholders = ", ".join(
        ["%s"] * len(columns)
    )

    insert_query = f"""
        INSERT INTO {table_name}
        ({column_list})
        VALUES ({placeholders})
    """

    # --------------------------------------------------------
    # Read CSV in chunks
    # --------------------------------------------------------

    for df in pd.read_csv(
        file_path,
        chunksize=CHUNK_SIZE
    ):

        chunk_number += 1

        # ----------------------------------------------------
        # Keep only required columns
        # ----------------------------------------------------

        df = df[columns]

        # ----------------------------------------------------
        # Convert Pandas NaN to Python None
        # ----------------------------------------------------

        df = df.astype(object).where(
            pd.notna(df),
            None
        )

        # ----------------------------------------------------
        # Convert DataFrame rows to tuples
        # ----------------------------------------------------

        data = []

        for row in df.itertuples(
            index=False,
            name=None
        ):

            converted_row = tuple(
                value.item()
                if hasattr(value, "item")
                else value
                for value in row
            )

            data.append(converted_row)

        # ----------------------------------------------------
        # Insert chunk into MySQL
        # ----------------------------------------------------

        cursor.executemany(
            insert_query,
            data
        )

        # ----------------------------------------------------
        # Commit this chunk
        # ----------------------------------------------------

        connection.commit()

        total_rows += len(data)

        print(
            f"Chunk {chunk_number:>4} | "
            f"Inserted: {len(data):>6,} | "
            f"Total: {total_rows:>10,}"
        )

    # --------------------------------------------------------
    # Calculate elapsed time
    # --------------------------------------------------------

    elapsed_time = time.time() - start_time

    print("\n" + "-" * 70)
    print(f"COMPLETED: {table_name}")
    print(f"Total rows inserted : {total_rows:,}")
    print(f"Time taken          : {elapsed_time:.2f} seconds")
    print("-" * 70)

    return total_rows


# ============================================================
# 6. INGEST ALL TABLES
# ============================================================

print("\n" + "=" * 70)
print("STARTING OLIST DATA INGESTION")
print("=" * 70)

overall_start_time = time.time()

ingestion_results = {}

try:

    for file_name, config in TABLE_CONFIG.items():

        rows_inserted = ingest_csv_to_mysql(
            file_name=file_name,
            table_name=config["table"],
            columns=config["columns"]
        )

        ingestion_results[
            config["table"]
        ] = rows_inserted


    # ========================================================
    # 7. FINAL SUMMARY
    # ========================================================

    overall_elapsed_time = (
        time.time() - overall_start_time
    )

    print("\n\n" + "=" * 70)
    print("INGESTION SUMMARY")
    print("=" * 70)

    for table_name, row_count in ingestion_results.items():

        print(
            f"{table_name:<45} "
            f"{row_count:>10,} rows"
        )

    print("-" * 70)

    total_rows = sum(
        ingestion_results.values()
    )

    print(
        f"{'TOTAL':<45} "
        f"{total_rows:>10,} rows"
    )

    print(
        f"\nTotal ingestion time: "
        f"{overall_elapsed_time:.2f} seconds"
    )

    print("\nALL TABLES INGESTED SUCCESSFULLY.")


# ============================================================
# 8. ERROR HANDLING
# ============================================================

except Exception as error:

    print("\n" + "=" * 70)
    print("INGESTION FAILED")
    print("=" * 70)

    print(f"Error: {error}")

    # Roll back any uncommitted transaction
    connection.rollback()

    raise


# ============================================================
# 9. CLOSE MYSQL CONNECTION
# ============================================================

finally:

    cursor.close()
    connection.close()

    print("\nMySQL connection closed.")