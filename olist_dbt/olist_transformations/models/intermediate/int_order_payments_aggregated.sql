
WITH payments AS (

    SELECT
        order_id,
        payment_value,
        payment_type,
        payment_sequential,
        payment_installments
    FROM {{ ref('stg_order_payments') }}

)

SELECT
    order_id,

    SUM(payment_value) AS total_payment_value,

    COUNT(*) AS payment_record_count,

    COUNT(DISTINCT payment_type) AS distinct_payment_type_count,

    SUM(payment_installments) AS total_installments,

    MAX(payment_sequential) AS max_payment_sequential

FROM payments

GROUP BY order_id
