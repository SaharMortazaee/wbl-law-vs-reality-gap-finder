
-- Test: Each economy-year combination must be unique.
-- Expected result: 0 rows.

SELECT
    economy,
    report_year,
    COUNT(*) AS record_count

FROM {{ ref('stg_wbl_childcare') }}

GROUP BY
    economy,
    report_year

HAVING COUNT(*) > 1
