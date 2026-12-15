
SELECT
    NULLIF(TRIM(ORDER_ID), '') AS order_id,

    NULLIF(
        LOWER(TRIM(PAYMENT_TYPE)),
        ''
    ) AS payment_type,

    TRY_TO_DECIMAL(
        TO_VARCHAR(PAYMENT_VALUE),
        12,
        2
    ) AS payment_value,

    TRY_TO_NUMBER(
        TO_VARCHAR(PAYMENT_SEQUENTIAL)
    ) AS payment_sequential,

    TRY_TO_NUMBER(
        TO_VARCHAR(PAYMENT_INSTALLMENTS)
    ) AS payment_installments

FROM {{ source('mysql_ingestion', 'OLIST_ORDER_PAYMENTS') }}
