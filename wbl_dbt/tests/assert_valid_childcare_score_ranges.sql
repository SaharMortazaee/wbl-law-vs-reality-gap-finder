
-- Test: Childcare topic scores must be within 0-100.
-- NULL scores are permitted here.
-- Expected result: 0 rows.

SELECT
    economy,
    report_year,
    lf_childcare_score,
    sf_childcare_score,
    ep_childcare_score

FROM {{ ref('stg_wbl_childcare') }}

WHERE
    (lf_childcare_score IS NOT NULL
        AND (lf_childcare_score < 0 OR lf_childcare_score > 100))

    OR (sf_childcare_score IS NOT NULL
        AND (sf_childcare_score < 0 OR sf_childcare_score > 100))

    OR (ep_childcare_score IS NOT NULL
        AND (ep_childcare_score < 0 OR ep_childcare_score > 100))
