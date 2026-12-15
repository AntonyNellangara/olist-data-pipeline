
SELECT
    NULLIF(TRIM(SELLER_ID), '') AS seller_id,

    NULLIF(
        TRIM(SELLER_CITY),
        ''
    ) AS seller_city,

    NULLIF(
        UPPER(TRIM(SELLER_STATE)),
        ''
    ) AS seller_state,

    LPAD(
        TO_VARCHAR(SELLER_ZIP_CODE_PREFIX),
        5,
        '0'
    ) AS seller_zip_code_prefix

FROM {{ source('mysql_ingestion', 'OLIST_SELLERS') }}

