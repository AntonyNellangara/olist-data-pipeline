
WITH order_dates AS (

    SELECT
        TO_DATE(order_purchase_timestamp) AS date_day
    FROM {{ ref('stg_orders') }}
    WHERE order_purchase_timestamp IS NOT NULL

),

date_range AS (

    SELECT
        MIN(date_day) AS min_date,
        MAX(date_day) AS max_date
    FROM order_dates

),

calendar AS (

    SELECT
        DATEADD(
            day,
            SEQ4(),
            min_date
        )::DATE AS date_day
    FROM date_range,
         TABLE(GENERATOR(ROWCOUNT => 10000))
    WHERE DATEADD(day, SEQ4(), min_date) <= max_date

)

SELECT
    TO_NUMBER(TO_CHAR(date_day, 'YYYYMMDD')) AS date_key,
    date_day,
    YEAR(date_day) AS year,
    QUARTER(date_day) AS quarter,
    MONTH(date_day) AS month,
    MONTHNAME(date_day) AS month_name,
    DAY(date_day) AS day_of_month,
    DAYOFWEEKISO(date_day) AS day_of_week,
    DAYNAME(date_day) AS day_name,
    WEEKOFYEAR(date_day) AS week_of_year,
    CASE
        WHEN DAYOFWEEKISO(date_day) IN (6, 7)
            THEN TRUE
        ELSE FALSE
    END AS is_weekend

FROM calendar
