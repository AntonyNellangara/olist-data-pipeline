    
SELECT
    NULLIF(TRIM(ORDER_ID), '') AS order_id,

    NULLIF(TRIM(REVIEW_ID), '') AS review_id,

    TRY_TO_NUMBER(
        TO_VARCHAR(REVIEW_SCORE)
    ) AS review_score,

    NULLIF(
        TRIM(REVIEW_COMMENT_TITLE),
        ''
    ) AS review_comment_title,

    REVIEW_CREATION_DATE AS review_creation_date,

    NULLIF(
        TRIM(REVIEW_COMMENT_MESSAGE),
        ''
    ) AS review_comment_message,

    REVIEW_ANSWER_TIMESTAMP AS review_answer_timestamp

FROM {{ source('mysql_ingestion', 'OLIST_ORDER_REVIEWS') }}
