
WITH order_items AS (

    SELECT *
    FROM {{ ref('stg_order_items') }}

),

orders AS (

    SELECT
        order_id,
        customer_id,
        order_status,
        order_purchase_timestamp,
        order_delivered_customer_date,
        order_estimated_delivery_date
    FROM {{ ref('stg_orders') }}

),

products AS (

    SELECT
        product_id,
        product_category_name,
        product_weight_g
    FROM {{ ref('stg_products') }}

),

sellers AS (

    SELECT
        seller_id,
        seller_city,
        seller_state
    FROM {{ ref('stg_sellers') }}

)

SELECT
    oi.order_id,
    oi.order_item_id,
    o.customer_id,
    oi.product_id,
    p.product_category_name,
    p.product_weight_g,
    oi.seller_id,
    s.seller_city,
    s.seller_state,
    o.order_status,
    o.order_purchase_timestamp,
    o.order_delivered_customer_date,
    o.order_estimated_delivery_date,
    oi.price,
    oi.freight_value,
    oi.shipping_limit_date

FROM order_items AS oi

LEFT JOIN orders AS o
    ON oi.order_id = o.order_id

LEFT JOIN products AS p
    ON oi.product_id = p.product_id

LEFT JOIN sellers AS s
    ON oi.seller_id = s.seller_id
