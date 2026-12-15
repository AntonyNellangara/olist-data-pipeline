import os
import pandas as pd

from snowflake.connector import connect
from snowflake.connector.pandas_tools import write_pandas


# Configuring the connection and data folder
DATA_FOLDER = (
    r"C:\Users\anton\OneDrive\Desktop\New begining"
    r"\DE Project\raw_data"
)

SNOWFLAKE_ACCOUNT = "OAKAUBP-RN17534"
SNOWFLAKE_USER = "ANTONYROYNELLANGARA"
SNOWFLAKE_DATABASE = "OLIST_INGESTION_DB"
SNOWFLAKE_SCHEMA = "PYTHON_INGESTION"
SNOWFLAKE_WAREHOUSE = "DATA_ENGINEER_WH"
SNOWFLAKE_ROLE = "DATA_ENGINEER"


# Creating the table mapping
TABLE_MAPPING = {
    "olist_customers_dataset.csv": "OLIST_CUSTOMERS",
    "olist_geolocation_dataset.csv": "OLIST_GEOLOCATION",
    "olist_order_items_dataset.csv": "OLIST_ORDER_ITEMS",
    "olist_order_payments_dataset.csv": "OLIST_ORDER_PAYMENTS",
    "olist_order_reviews_dataset.csv": "OLIST_ORDER_REVIEWS",
    "olist_orders_dataset.csv": "OLIST_ORDERS",
    "olist_products_dataset.csv": "OLIST_PRODUCTS",
    "olist_sellers_dataset.csv": "OLIST_SELLERS",
    "product_category_name_translation.csv":
        "PRODUCT_CATEGORY_NAME_TRANSLATION",
}


# Creating the function to connect to Snowflake
def create_snowflake_connection():
    print("Connecting to Snowflake...", flush=True)

    connection = connect(
        account=SNOWFLAKE_ACCOUNT,
        user=SNOWFLAKE_USER,
        authenticator="SNOWFLAKE",
        password = "SHARONrosevadde@178",
        role=SNOWFLAKE_ROLE,
        warehouse=SNOWFLAKE_WAREHOUSE,
        database=SNOWFLAKE_DATABASE,
        schema=SNOWFLAKE_SCHEMA,
        login_timeout=60,
        network_timeout=60,
    )

    print("Snowflake connection successful!", flush=True)

    return connection


# Calling the function
connection = create_snowflake_connection()
#connection.close()
#print("Snowflake connection closed.")


#Function to Verify all the files exist 
def check_files():
    print("\nChecking CSV files...\n")

    for file_name in TABLE_MAPPING.keys():
        file_path = os.path.join(DATA_FOLDER, file_name)

        if os.path.isfile(file_path):
            print(f"FOUND: {file_name}")
        else:
            print(f"MISSING: {file_name}")

#calling the check_files function:
check_files()


#Function to check if the code can read all the csv files
def read_and_inspect_all_csv_files():
    dataframes = {}

    print("\n" + "=" * 70)
    print("READING AND INSPECTING ALL CSV FILES")
    print("=" * 70)

    for file_name in TABLE_MAPPING.keys():

        file_path = os.path.join(DATA_FOLDER, file_name)

        print("\n" + "-" * 70)
        print(f"File name: {file_name}")
        print("-" * 70)

        try:
            # Read the CSV file
            df = pd.read_csv(file_path, low_memory=False)

            # Store the DataFrame for later use
            dataframes[file_name] = df

            # Display file details
            print("Status: Successfully read")
            print("Number of rows:", len(df))
            print("Number of columns:", len(df.columns))

            print("\nColumn names:")
            print(df.columns.tolist())

            print("\nFirst 5 rows:")
            print(df.head().to_string(index=False))

        except Exception as error:
            print(f"Error reading {file_name}: {error}")

    print("\n" + "=" * 70)
    print("CSV READING SUMMARY")
    print("=" * 70)

    print("Total files configured:", len(TABLE_MAPPING))
    print("Files successfully read:", len(dataframes))
    print("Files failed:", len(TABLE_MAPPING) - len(dataframes))

    return dataframes

#Calling the read_and_inspect_csv function
all_dataframes = read_and_inspect_all_csv_files()


#checking whether all the tables are present in snowflake
# Step 4: Check whether all 9 tables exist in Snowflake
def check_all_snowflake_tables(connection):
    print("\n" + "=" * 70)
    print("CHECKING ALL SNOWFLAKE TABLES")
    print("=" * 70)

    existing_tables = []
    missing_tables = []

    cursor = connection.cursor()

    try:
        for table_name in TABLE_MAPPING.values():

            query = """
                SELECT COUNT(*)
                FROM INFORMATION_SCHEMA.TABLES
                WHERE TABLE_SCHEMA = %s
                  AND TABLE_NAME = %s
            """

            cursor.execute(
                query,
                (SNOWFLAKE_SCHEMA, table_name)
            )

            result = cursor.fetchone()[0]

            if result > 0:
                print(f"EXISTS  : {table_name}")
                existing_tables.append(table_name)
            else:
                print(f"MISSING : {table_name}")
                missing_tables.append(table_name)

    finally:
        cursor.close()

    print("\n" + "=" * 70)
    print("TABLE VERIFICATION SUMMARY")
    print("=" * 70)

    print("Total tables checked:", len(TABLE_MAPPING))
    print("Tables that exist:", len(existing_tables))
    print("Tables missing:", len(missing_tables))

    if missing_tables:
        print("\nTables that need to be created:")
        for table_name in missing_tables:
            print(f"- {table_name}")
    else:
        print("\nAll 9 tables exist in Snowflake!")

    return existing_tables, missing_tables



#Check the status of all tables in snowflake
existing_tables, missing_tables = check_all_snowflake_tables(connection)


#Function to check if the tables are empty or not
def check_if_tables_are_empty(connection):
    print("\n" + "=" * 70)
    print("CHECKING IF SNOWFLAKE TABLES ARE EMPTY")
    print("=" * 70)

    table_status = {}
    cursor = connection.cursor()

    try:
        for table_name in TABLE_MAPPING.values():

            query = f"""
                SELECT COUNT(*)
                FROM "{SNOWFLAKE_DATABASE}"."{SNOWFLAKE_SCHEMA}"."{table_name}"
            """

            cursor.execute(query)
            row_count = cursor.fetchone()[0]

            if row_count == 0:
                status = "EMPTY"
            else:
                status = "NOT EMPTY"

            table_status[table_name] = {
                "row_count": row_count,
                "status": status
            }

            print(
                f"{table_name:<40} "
                f"{status:<12} "
                f"Rows: {row_count:,}"
            )

    finally:
        cursor.close()

    empty_tables = [
        table for table, details in table_status.items()
        if details["row_count"] == 0
    ]

    non_empty_tables = [
        table for table, details in table_status.items()
        if details["row_count"] > 0
    ]

    print("\n" + "=" * 70)
    print("SUMMARY")
    print("=" * 70)

    print("Total tables checked:", len(table_status))
    print("Empty tables:", len(empty_tables))
    print("Non-empty tables:", len(non_empty_tables))

    if len(empty_tables) == len(TABLE_MAPPING):
        print("\nAll 9 tables are empty. Ready for initial ingestion.")

    elif len(non_empty_tables) == len(TABLE_MAPPING):
        print("\nAll 9 tables contain data. Check before reloading.")

    else:
        print("\nSome tables are empty and others contain data.")
        print("Review the results before ingestion.")

    return table_status



#Calling the function to see if tables are empty or not
table_status = check_if_tables_are_empty(connection)


#Function to load all the tables
# Step 7: Load all 9 CSV files into Snowflake

def load_all_tables_to_snowflake(connection, dataframes):
    print("\n" + "=" * 70)
    print("STARTING SNOWFLAKE DATA INGESTION")
    print("=" * 70)

    load_results = {}
    cursor = connection.cursor()

    try:
        for file_name, table_name in TABLE_MAPPING.items():

            print("\n" + "-" * 70)
            print(f"Source file: {file_name}")
            print(f"Target table: {table_name}")
            print("-" * 70)

            try:
                # Step 1: Check whether the DataFrame exists
                if file_name not in dataframes:
                    raise ValueError(
                        f"DataFrame not available for {file_name}"
                    )

                df = dataframes[file_name]

                print("Source rows:", len(df))

                # Step 2: Truncate the target table
                truncate_query = (
                    f'TRUNCATE TABLE '
                    f'"{SNOWFLAKE_DATABASE}".'
                    f'"{SNOWFLAKE_SCHEMA}".'
                    f'"{table_name}"'
                )

                cursor.execute(truncate_query)

                print(f"Table {table_name} truncated successfully.")

                # Step 3: Load the DataFrame into Snowflake
                success, chunks, rows_loaded, output = write_pandas(
                    conn=connection,
                    df=df,
                    table_name=table_name,
                    database=SNOWFLAKE_DATABASE,
                    schema=SNOWFLAKE_SCHEMA,
                    quote_identifiers=False
                )

                # Step 4: Record the result
                if success and rows_loaded == len(df):
                    status = "SUCCESS"
                else:
                    status = "FAILED"

                load_results[table_name] = {
                    "status": status,
                    "source_rows": len(df),
                    "rows_loaded": rows_loaded
                }

                print("Load status:", status)
                print("Rows loaded:", rows_loaded)
                print("Chunks loaded:", chunks)

            except Exception as error:
                load_results[table_name] = {
                    "status": "FAILED",
                    "source_rows": (
                        len(dataframes[file_name])
                        if file_name in dataframes
                        else 0
                    ),
                    "rows_loaded": 0,
                    "error": str(error)
                }

                print(f"ERROR loading {table_name}: {error}")

    finally:
        cursor.close()

    # Step 5: Print the final summary
    print("\n" + "=" * 70)
    print("SNOWFLAKE INGESTION SUMMARY")
    print("=" * 70)

    for table_name, result in load_results.items():
        print(
            f"{table_name:<40} "
            f"{result['status']:<10} "
            f"Rows loaded: {result['rows_loaded']:,}"
        )

    successful_tables = sum(
        1 for result in load_results.values()
        if result["status"] == "SUCCESS"
    )

    failed_tables = len(load_results) - successful_tables

    print("\nTotal tables processed:", len(load_results))
    print("Successful tables:", successful_tables)
    print("Failed tables:", failed_tables)

    return load_results


#Calling the function to load the tables 
load_results = load_all_tables_to_snowflake(connection, all_dataframes)
connection.close()