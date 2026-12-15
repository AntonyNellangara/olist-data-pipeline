DELIMITER $$

DROP PROCEDURE IF EXISTS inital_table_creation_python $$

CREATE PROCEDURE inital_table_creation_python()
BEGIN

    /*
    ============================================================
    PROCEDURE: inital_table_creation_python

    PURPOSE:
        Creates the raw_data_python database and all 9 Olist
        source tables required for the initial Python-based
        data ingestion.

        The database and tables are recreated from scratch
        so that the environment starts from a clean state.

        DATA FLOW:

        Olist CSV Files
              ↓
            Python
              ↓
        raw_data_python
              ↓
          9 MySQL Tables
    ============================================================
    */


    -- ==========================================================
    -- 1. CREATE DATABASE
    -- ==========================================================

    DROP DATABASE IF EXISTS raw_data_python;

    CREATE DATABASE raw_data_python;


    -- ==========================================================
    -- 2. CREATE olist_customers
    -- ==========================================================

    DROP TABLE IF EXISTS raw_data_python.olist_customers;

    CREATE TABLE raw_data_python.olist_customers (
        customer_id VARCHAR(50) NOT NULL,
        customer_unique_id VARCHAR(50) NOT NULL,
        customer_zip_code_prefix INT NOT NULL,
        customer_city VARCHAR(100) NOT NULL,
        customer_state CHAR(2) NOT NULL,

        PRIMARY KEY (customer_id)
    );


    -- ==========================================================
    -- 3. CREATE olist_geolocation
    -- ==========================================================

    DROP TABLE IF EXISTS raw_data_python.olist_geolocation;

    CREATE TABLE raw_data_python.olist_geolocation (
        geolocation_zip_code_prefix INT NOT NULL,
        geolocation_lat DECIMAL(10, 8) NOT NULL,
        geolocation_lng DECIMAL(11, 8) NOT NULL,
        geolocation_city VARCHAR(100) NOT NULL,
        geolocation_state CHAR(2) NOT NULL
    );


    -- ==========================================================
    -- 4. CREATE olist_order_items
    -- ==========================================================

    DROP TABLE IF EXISTS raw_data_python.olist_order_items;

    CREATE TABLE raw_data_python.olist_order_items (
        order_id VARCHAR(50) NOT NULL,
        order_item_id INT NOT NULL,
        product_id VARCHAR(50) NOT NULL,
        seller_id VARCHAR(50) NOT NULL,
        shipping_limit_date DATETIME NOT NULL,
        price DECIMAL(10, 2) NOT NULL,
        freight_value DECIMAL(10, 2) NOT NULL,

        PRIMARY KEY (order_id, order_item_id)
    );


    -- ==========================================================
    -- 5. CREATE olist_order_payments
    -- ==========================================================

    DROP TABLE IF EXISTS raw_data_python.olist_order_payments;

    CREATE TABLE raw_data_python.olist_order_payments (
        order_id VARCHAR(50) NOT NULL,
        payment_sequential INT NOT NULL,
        payment_type VARCHAR(50) NOT NULL,
        payment_installments INT NOT NULL,
        payment_value DECIMAL(10, 2) NOT NULL,

        PRIMARY KEY (order_id, payment_sequential)
    );


    -- ==========================================================
    -- 6. CREATE olist_order_reviews
    -- ==========================================================

    DROP TABLE IF EXISTS raw_data_python.olist_order_reviews;

    CREATE TABLE raw_data_python.olist_order_reviews (
        review_id VARCHAR(50) NOT NULL,
        order_id VARCHAR(50) NOT NULL,
        review_score INT NOT NULL,
        review_comment_title VARCHAR(255),
        review_comment_message TEXT,
        review_creation_date DATETIME NOT NULL,
        review_answer_timestamp DATETIME NOT NULL
    );


    -- ==========================================================
    -- 7. CREATE olist_orders
    -- ==========================================================

    DROP TABLE IF EXISTS raw_data_python.olist_orders;

    CREATE TABLE raw_data_python.olist_orders (
        order_id VARCHAR(50) NOT NULL,
        customer_id VARCHAR(50) NOT NULL,
        order_status VARCHAR(30) NOT NULL,
        order_purchase_timestamp DATETIME NOT NULL,
        order_approved_at DATETIME,
        order_delivered_carrier_date DATETIME,
        order_delivered_customer_date DATETIME,
        order_estimated_delivery_date DATETIME NOT NULL,

        PRIMARY KEY (order_id)
    );


    -- ==========================================================
    -- 8. CREATE olist_products
    -- ==========================================================

    DROP TABLE IF EXISTS raw_data_python.olist_products;

    CREATE TABLE raw_data_python.olist_products (
        product_id VARCHAR(50) NOT NULL,
        product_category_name VARCHAR(100),
        product_name_lenght INT,
        product_description_lenght INT,
        product_photos_qty INT,
        product_weight_g DECIMAL(10, 2),
        product_length_cm DECIMAL(10, 2),
        product_height_cm DECIMAL(10, 2),
        product_width_cm DECIMAL(10, 2),

        PRIMARY KEY (product_id)
    );


    -- ==========================================================
    -- 9. CREATE olist_sellers
    -- ==========================================================

    DROP TABLE IF EXISTS raw_data_python.olist_sellers;

    CREATE TABLE raw_data_python.olist_sellers (
        seller_id VARCHAR(50) NOT NULL,
        seller_zip_code_prefix INT NOT NULL,
        seller_city VARCHAR(100) NOT NULL,
        seller_state CHAR(2) NOT NULL,

        PRIMARY KEY (seller_id)
    );


    -- ==========================================================
    -- 10. CREATE product_category_name_translation
    -- ==========================================================

    DROP TABLE IF EXISTS raw_data_python.product_category_name_translation;

    CREATE TABLE raw_data_python.product_category_name_translation (
        product_category_name VARCHAR(100) NOT NULL,
        product_category_name_english VARCHAR(100) NOT NULL,

        PRIMARY KEY (product_category_name)
    );


END $$

DELIMITER ;


-- ==========================================================
-- CALLING THE STORED PROCEDURE
-- FOR TABLE CREATION
-- ==========================================================

CALL inital_table_creation_python();

-- ==========================================================
-- CREATING THE STORED PROCEDURE ingestion_check_python
-- TO SEE IF THE TABLES IN raw_data_python HAVE BEEN 
-- INGESTED CORRECTLY USING PYTHON
-- ==========================================================


DELIMITER $$

DROP PROCEDURE IF EXISTS ingestion_check_python$$

CREATE PROCEDURE ingestion_check_python()
BEGIN

    SELECT 'olist_customers' AS table_name, COUNT(*) AS row_count
    FROM raw_data_python.olist_customers
    UNION ALL
    SELECT 'olist_geolocation', COUNT(*)
    FROM raw_data_python.olist_geolocation
    UNION ALL
    SELECT 'olist_order_items', COUNT(*)
    FROM raw_data_python.olist_order_items
    UNION ALL
    SELECT 'olist_order_payments', COUNT(*)
    FROM raw_data_python.olist_order_payments
    UNION ALL
    SELECT 'olist_order_reviews', COUNT(*)
    FROM raw_data_python.olist_order_reviews
    UNION ALL
    SELECT 'olist_orders', COUNT(*)
    FROM raw_data_python.olist_orders
    UNION ALL
    SELECT 'olist_products', COUNT(*)
    FROM raw_data_python.olist_products
    UNION ALL
    SELECT 'olist_sellers', COUNT(*)
    FROM raw_data_python.olist_sellers
    UNION ALL
    SELECT 'product_category_name_translation', COUNT(*)
    FROM raw_data_python.product_category_name_translation;

END $$

DELIMITER ;

-- ----------------------------
-- CALLING THE STORED PROCEDURE ingetion_check_python --
-- ----------------------------
call ingestion_check_python();


