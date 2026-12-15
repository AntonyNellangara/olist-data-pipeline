
SELECT
    REVIEW_ID,
    ORDER_ID,
    REVIEW_SCORE
FROM {{ ref('int_order_reviews') }}
WHERE REVIEW_ID IS NOT NULL
