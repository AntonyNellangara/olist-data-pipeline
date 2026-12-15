
SELECT
    product_id AS product_key,
    product_id,
    product_category_name,
    product_weight_g,
    product_length_cm,
    product_height_cm,
    product_width_cm,
    product_photos_qty,
    product_name_length,
    product_description_length

FROM {{ ref('stg_products') }}
