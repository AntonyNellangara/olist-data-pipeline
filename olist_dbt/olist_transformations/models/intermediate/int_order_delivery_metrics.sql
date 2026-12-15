
WITH orders AS (

    SELECT
        order_id,
        customer_id,
        order_status,
        order_purchase_timestamp,
        order_delivered_carrier_date,
        order_delivered_customer_date,
        order_estimated_delivery_date
    FROM {{ ref('stg_orders') }}

)

SELECT
    order_id,
    customer_id,
    order_status,
    order_purchase_timestamp,
    order_delivered_carrier_date,
    order_delivered_customer_date,
    order_estimated_delivery_date,

    DATEDIFF(
        'day',
        order_purchase_timestamp,
        order_delivered_customer_date
    ) AS days_to_deliver,

    DATEDIFF(
        'day',
        order_purchase_timestamp,
        order_estimated_delivery_date
    ) AS estimated_days_to_deliver,

    DATEDIFF(
        'day',
        order_estimated_delivery_date,
        order_delivered_customer_date
    ) AS delivery_delay_days,

    CASE
        WHEN order_status = 'DELIVERED'
             AND order_delivered_customer_date IS NULL
            THEN 'Missing Delivery Date'

        WHEN order_status != 'DELIVERED'
            THEN 'Not Delivered'

        WHEN order_delivered_customer_date
             <= order_estimated_delivery_date
            THEN 'On Time or Early'

        WHEN order_delivered_customer_date
             > order_estimated_delivery_date
            THEN 'Late'

        ELSE 'Unknown'
    END AS delivery_performance

FROM orders
