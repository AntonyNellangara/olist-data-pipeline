
WITH order_items AS (

    SELECT
        order_id,
        order_item_id,
        customer_id,
        product_id,
        product_category_name,
        product_weight_g,
        seller_id,
        seller_city,
        seller_state,
        order_purchase_timestamp,
        price,
        freight_value,
        shipping_limit_date
    FROM {{ ref('int_order_items_enriched') }}

)

SELECT
    order_id,
    order_item_id,
    customer_id,
    product_id,
    product_category_name,
    product_weight_g,
    seller_id,
    seller_city,
    seller_state,
    order_purchase_timestamp,
    shipping_limit_date,
    price,
    freight_value,

    price + COALESCE(freight_value, 0) AS total_item_value

FROM order_items
