
SELECT
    NULLIF(TRIM(CUSTOMER_ID), '') AS customer_id,
    NULLIF(TRIM(CUSTOMER_UNIQUE_ID), '') AS customer_unique_id,
    NULLIF(TRIM(CUSTOMER_CITY), '') AS customer_city,
    NULLIF(TRIM(CUSTOMER_STATE), '') AS customer_state,
    LPAD(
        TO_VARCHAR(CUSTOMER_ZIP_CODE_PREFIX),
        5,
        '0'
    ) AS customer_zip_code_prefix

FROM {{ source('mysql_ingestion', 'OLIST_CUSTOMERS') }}
