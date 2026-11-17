
-- Test: Detailed LF and EP scores must be
-- within their respective scoring ranges.
--
-- LF: 0 to 1
-- EP: 0 to 4
--
-- NULL values are allowed.
-- Expected result: 0 rows.

SELECT
    economy,
    category,
    indicator_code,
    indicator_name,
    lf_indicator_score,
    ep_indicator_score

FROM {{ ref('mart_wbl_2026_indicator_details') }}

WHERE
    (
        lf_indicator_score IS NOT NULL
        AND (
            lf_indicator_score < 0
            OR lf_indicator_score > 1
        )
    )

    OR

    (
        ep_indicator_score IS NOT NULL
        AND (
            ep_indicator_score < 0
            OR ep_indicator_score > 4
        )
    )
