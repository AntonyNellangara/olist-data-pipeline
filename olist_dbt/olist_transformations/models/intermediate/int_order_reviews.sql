
WITH reviews AS (

    SELECT
        order_id,
        review_id,
        review_score,
        review_comment_title,
        review_comment_message,
        review_creation_date,
        review_answer_timestamp
    FROM {{ ref('stg_order_reviews') }}

)

SELECT
    order_id,
    review_id,
    review_score,
    review_comment_title,
    review_comment_message,
    review_creation_date,
    review_answer_timestamp,

    CASE
        WHEN review_score IN (1, 2) THEN 'Negative'
        WHEN review_score = 3 THEN 'Neutral'
        WHEN review_score IN (4, 5) THEN 'Positive'
        ELSE 'Unknown'
    END AS review_sentiment_category,

    DATEDIFF(
        'day',
        review_creation_date,
        review_answer_timestamp
    ) AS days_to_answer_review

FROM reviews
