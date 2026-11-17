
-- Test: Each economy-category-indicator
-- combination must be unique for each report year.
-- Expected result: 0 rows.

SELECT
    economy_code,
    report_year,
    category,
    indicator_code,
    COUNT(*) AS record_count

FROM {{ ref('mart_wbl_2026_indicator_details') }}

GROUP BY
    economy_code,
    report_year,
    category,
    indicator_code

HAVING COUNT(*) > 1
