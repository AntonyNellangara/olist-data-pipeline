
SELECT
    NULLIF(TRIM(ORDER_ID), '') AS order_id,

    NULLIF(TRIM(CUSTOMER_ID), '') AS customer_id,

    NULLIF(
        UPPER(TRIM(ORDER_STATUS)),
        ''
    ) AS order_status,

    ORDER_PURCHASE_TIMESTAMP AS order_purchase_timestamp,

    ORDER_APPROVED_AT AS order_approved_at,

    ORDER_DELIVERED_CARRIER_DATE AS order_delivered_carrier_date,

    ORDER_DELIVERED_CUSTOMER_DATE AS order_delivered_customer_date,

    ORDER_ESTIMATED_DELIVERY_DATE AS order_estimated_delivery_date

FROM {{ source('mysql_ingestion', 'OLIST_ORDERS') }}dbt compile --select stg_orders
