
SELECT
    NULLIF(TRIM(ORDER_ID), '') AS order_id,
    TRY_TO_NUMBER(TO_VARCHAR(ORDER_ITEM_ID)) AS order_item_id,
    NULLIF(TRIM(PRODUCT_ID), '') AS product_id,
    NULLIF(TRIM(SELLER_ID), '') AS seller_id,
    TRY_TO_DECIMAL(TO_VARCHAR(PRICE), 12, 2) AS price,
    TRY_TO_DECIMAL(TO_VARCHAR(FREIGHT_VALUE), 12, 2) AS freight_value,
    SHIPPING_LIMIT_DATE AS shipping_limit_date

FROM {{ source('mysql_ingestion', 'OLIST_ORDER_ITEMS') }}
