
SELECT
    customer_id AS customer_key,
    customer_id,
    customer_unique_id,
    customer_city,
    customer_state,
    customer_zip_code_prefix,
    total_orders,
    delivered_orders,
    canceled_orders,
    first_order_date,
    most_recent_order_date

FROM {{ ref('int_customers') }}
