
SELECT
    seller_id AS seller_key,
    seller_id,
    seller_city,
    seller_state,
    seller_zip_code_prefix

FROM {{ ref('stg_sellers') }}
