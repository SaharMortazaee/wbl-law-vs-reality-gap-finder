
/*
Test: Pay economy-year uniqueness

Expected grain:
One record per economy and reporting year.

The test fails if any economy-year combination
appears more than once.
*/

SELECT
    economy,
    report_year,
    COUNT(*) AS record_count

FROM {{ ref('stg_wbl_pay') }}

GROUP BY
    economy,
    report_year

HAVING COUNT(*) > 1
