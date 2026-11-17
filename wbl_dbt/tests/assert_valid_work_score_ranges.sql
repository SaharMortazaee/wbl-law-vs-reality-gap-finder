
-- Test: Overall Work topic scores must be within 0-100.
-- Missing EP scores are allowed.
-- Expected result: 0 rows.

SELECT
    economy,
    report_year,
    lf_work_score,
    sf_work_score,
    ep_work_score

FROM {{ ref('stg_wbl_work') }}

WHERE
    (lf_work_score IS NOT NULL
        AND (lf_work_score < 0 OR lf_work_score > 100))

    OR (sf_work_score IS NOT NULL
        AND (sf_work_score < 0 OR sf_work_score > 100))

    OR (ep_work_score IS NOT NULL
        AND (ep_work_score < 0 OR ep_work_score > 100))
