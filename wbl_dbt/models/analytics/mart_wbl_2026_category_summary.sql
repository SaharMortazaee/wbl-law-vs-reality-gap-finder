
/*
Purpose:
Compare the ten WBL 2026 rights categories based on
the average gap between Legal Framework (LF)
and Enforcement Perceptions (EP).

Category selection:
Select the three categories with the highest
average LF-EP gaps for deeper investigation.

Notes:
- EP reflects expert perceptions of enforcement.
- Missing LF-EP gaps are excluded from averages.
- LF and EP averages use only economies with valid
  LF-EP comparisons.
- Available comparisons are counted to show
  how many economies contribute to each average.
*/

WITH category_summary AS (

    SELECT
        category,

        COUNT(*) AS total_economies,

        COUNT(lf_ep_gap) AS available_ep_comparisons,

        -- Average LF score for economies with valid LF-EP gaps
        ROUND(
            AVG(
                CASE
                    WHEN lf_ep_gap IS NOT NULL THEN lf_score
                END
            ), 2
        ) AS avg_lf_score,

        -- Average EP score for the same economies
        ROUND(
            AVG(
                CASE
                    WHEN lf_ep_gap IS NOT NULL THEN ep_score
                END
            ), 2
        ) AS avg_ep_score,

        -- Average gaps between the three scoring dimensions
        ROUND(AVG(lf_ep_gap), 2) AS avg_lf_ep_gap,

        ROUND(AVG(lf_sf_gap), 2) AS avg_lf_sf_gap

    FROM {{ ref('mart_wbl_2026_economy_category_gaps') }}

    GROUP BY category

)

SELECT
    *,

    ROW_NUMBER() OVER (
        ORDER BY avg_lf_ep_gap DESC, category
    ) AS lf_ep_gap_rank

FROM category_summary
