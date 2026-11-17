SELECT
    economy_code,
    report_year,
    COUNT(*) AS record_count
FROM {{ ref('stg_wbl_economy_scores') }}
GROUP BY
    economy_code,
    report_year
HAVING COUNT(*) > 1