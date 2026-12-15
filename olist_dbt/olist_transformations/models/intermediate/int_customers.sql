
WITH customers AS (

    SELECT
        customer_id,
        customer_unique_id,
        customer_city,
        customer_state,
        customer_zip_code_prefix
    FROM {{ ref('stg_customers') }}

),

customer_orders AS (

    SELECT
        customer_id,
        order_id,
        order_purchase_timestamp,
        order_status
    FROM {{ ref('stg_orders') }}

),

customer_order_summary AS (

    SELECT
        customer_id,
        COUNT(DISTINCT order_id) AS total_orders,
        MIN(order_purchase_timestamp) AS first_order_date,
        MAX(order_purchase_timestamp) AS most_recent_order_date,
        COUNT_IF(order_status = 'DELIVERED') AS delivered_orders,
        COUNT_IF(order_status = 'CANCELED') AS canceled_orders
    FROM customer_orders
    GROUP BY customer_id

)

SELECT
    c.customer_id,
    c.customer_unique_id,
    c.customer_city,
    c.customer_state,
    c.customer_zip_code_prefix,

    COALESCE(s.total_orders, 0) AS total_orders,
    COALESCE(s.delivered_orders, 0) AS delivered_orders,
    COALESCE(s.canceled_orders, 0) AS canceled_orders,
    s.first_order_date,
    s.most_recent_order_date

FROM customers AS c

LEFT JOIN customer_order_summary AS s
    ON c.customer_id = s.customer_id
