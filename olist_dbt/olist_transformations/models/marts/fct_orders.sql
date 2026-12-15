
WITH orders AS (

    SELECT
        order_id,
        customer_id,
        order_status,
        order_purchase_timestamp
    FROM {{ ref('stg_orders') }}

),

payments AS (

    SELECT
        order_id,
        total_payment_value,
        payment_record_count,
        distinct_payment_type_count,
        total_installments,
        max_payment_sequential
    FROM {{ ref('int_order_payments_aggregated') }}

),

delivery AS (

    SELECT
        order_id,
        order_delivered_customer_date,
        order_estimated_delivery_date,
        days_to_deliver,
        estimated_days_to_deliver,
        delivery_delay_days,
        delivery_performance
    FROM {{ ref('int_order_delivery_metrics') }}

)

SELECT
    o.order_id,
    o.customer_id,
    o.order_status,
    o.order_purchase_timestamp,

    p.total_payment_value,
    p.payment_record_count,
    p.distinct_payment_type_count,
    p.total_installments,
    p.max_payment_sequential,

    d.order_delivered_customer_date,
    d.order_estimated_delivery_date,
    d.days_to_deliver,
    d.estimated_days_to_deliver,
    d.delivery_delay_days,
    d.delivery_performance

FROM orders AS o

LEFT JOIN payments AS p
    ON o.order_id = p.order_id

LEFT JOIN delivery AS d
    ON o.order_id = d.order_id
