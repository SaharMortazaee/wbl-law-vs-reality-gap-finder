
-- Test: Pay topic scores must be within 0-100.
-- Missing EP scores are allowed.
-- Expected result: 0 rows.

SELECT
    economy,
    report_year,
    lf_pay_score,
    sf_pay_score,
    ep_pay_score

FROM {{ ref('stg_wbl_pay') }}

WHERE
    (lf_pay_score IS NOT NULL
        AND (lf_pay_score < 0 OR lf_pay_score > 100))

    OR (sf_pay_score IS NOT NULL
        AND (sf_pay_score < 0 OR sf_pay_score > 100))

    OR (ep_pay_score IS NOT NULL
        AND (ep_pay_score < 0 OR ep_pay_score > 100))
