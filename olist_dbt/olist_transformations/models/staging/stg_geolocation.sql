
SELECT
    TRY_TO_DOUBLE(GEOLOCATION_LAT) AS geolocation_lat,
    TRY_TO_DOUBLE(GEOLOCATION_LNG) AS geolocation_lng,

    NULLIF(
        TRIM(GEOLOCATION_CITY),
        ''
    ) AS geolocation_city,

    NULLIF(
        TRIM(GEOLOCATION_STATE),
        ''
    ) AS geolocation_state,

    LPAD(
        TO_VARCHAR(GEOLOCATION_ZIP_CODE_PREFIX),
        5,
        '0'
    ) AS geolocation_zip_code_prefix,

    CASE
        WHEN GEOLOCATION_LAT BETWEEN -90 AND 90
         AND GEOLOCATION_LNG BETWEEN -180 AND 180
        THEN TRUE
        ELSE FALSE
    END AS is_valid_coordinate_range

FROM {{ source('mysql_ingestion', 'OLIST_GEOLOCATION') }}
