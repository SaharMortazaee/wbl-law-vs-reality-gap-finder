
-- Test: Detect unexpected nonnumeric RAW values.
-- Expected result: 0 rows.

WITH raw_objects AS (

    SELECT
        "c1" AS economy,
        OBJECT_CONSTRUCT_KEEP_NULL(*) AS row_data
    FROM {{ source('wbl_raw', 'WBL_2026_CHILDCARE') }}

),

numeric_values AS (

    SELECT
        r.economy,
        f.key::STRING AS column_name,
        IFF(
            IS_NULL_VALUE(f.value),
            NULL,
            f.value::STRING
        ) AS raw_value

    FROM raw_objects r,
         LATERAL FLATTEN(INPUT => r.row_data) f

    WHERE f.key IN (
        'c6', 'c7', 'c8', 'c9',
        'c11', 'c18', 'c23', 'c32',
        'c40', 'c42', 'c44', 'c49',
        'c55', 'c56', 'c57', 'c58'
    )

)

SELECT
    economy,
    column_name,
    raw_value

FROM numeric_values

WHERE raw_value IS NOT NULL
  AND TRIM(raw_value) NOT IN ('', '..')
  AND TRY_TO_DOUBLE(raw_value) IS NULL
