
/*
Purpose:
Prepare WBL 2026 data to compare Legal Framework (LF),
Supportive Frameworks (SF), and Enforcement Perceptions (EP)
scores across economies and the ten rights categories.

Data transformation:
Convert the original economy-level data, where each rights
category has separate score columns, into a table with
one row per economy and rights category.

Gap calculations:
- LF-SF gap: Difference between legal protections and
  supportive frameworks.
- LF-EP gap: Difference between legal protections and
  perceived enforcement.

Notes:
- All category scores range from 0 to 100.
- Positive gaps indicate that LF scores are higher.
- EP represents expert perceptions, not actual enforcement.
- Missing scores produce NULL gaps.
*/

WITH economy_scores AS (

    SELECT *
    FROM {{ ref('stg_wbl_economy_scores') }}
    WHERE report_year = 2026

),

category_scores AS (

    SELECT economy, economy_code, region, income_group,
           'Safety' AS category,
           lf_safety AS lf_score,
           sf_safety AS sf_score,
           ep_safety AS ep_score
    FROM economy_scores

    UNION ALL

    SELECT economy, economy_code, region, income_group,
           'Mobility', lf_mobility, sf_mobility, ep_mobility
    FROM economy_scores

    UNION ALL

    SELECT economy, economy_code, region, income_group,
           'Work', lf_work, sf_work, ep_work
    FROM economy_scores

    UNION ALL

    SELECT economy, economy_code, region, income_group,
           'Pay', lf_pay, sf_pay, ep_pay
    FROM economy_scores

    UNION ALL

    SELECT economy, economy_code, region, income_group,
           'Marriage', lf_marriage, sf_marriage, ep_marriage
    FROM economy_scores

    UNION ALL

    SELECT economy, economy_code, region, income_group,
           'Parenthood', lf_parenthood, sf_parenthood, ep_parenthood
    FROM economy_scores

    UNION ALL

    SELECT economy, economy_code, region, income_group,
           'Childcare', lf_childcare, sf_childcare, ep_childcare
    FROM economy_scores

    UNION ALL

    SELECT economy, economy_code, region, income_group,
           'Entrepreneurship', lf_entrepreneurship,
           sf_entrepreneurship, ep_entrepreneurship
    FROM economy_scores

    UNION ALL

    SELECT economy, economy_code, region, income_group,
           'Assets', lf_assets, sf_assets, ep_assets
    FROM economy_scores

    UNION ALL

    SELECT economy, economy_code, region, income_group,
           'Pension', lf_pension, sf_pension, ep_pension
    FROM economy_scores

)

SELECT
    *,
    lf_score - sf_score AS lf_sf_gap,
    lf_score - ep_score AS lf_ep_gap

FROM category_scores
