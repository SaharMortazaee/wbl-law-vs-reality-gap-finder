
-- Test: Detailed indicator analytical data
-- must match the corresponding staging data.
--
-- Checks:
-- 1. Correct LF scores
-- 2. Correct EP scores
-- 3. NULL preservation
-- 4. Economy and indicator information
-- 5. Missing or unexpected records
--
-- Expected result: 0 rows.

WITH pay_expected AS (

    SELECT
        p.economy,
        p.economy_code,
        p.region,
        p.income_group,
        p.report_year,
        'Pay' AS category,

        f.value:code::STRING AS indicator_code,
        f.value:name::STRING AS indicator_name,

        TRY_TO_DOUBLE(f.value:lf::STRING)
            AS lf_indicator_score,

        TRY_TO_DOUBLE(f.value:ep::STRING)
            AS ep_indicator_score

    FROM {{ ref('stg_wbl_pay') }} p,

    LATERAL FLATTEN(
        INPUT => ARRAY_CONSTRUCT(

            OBJECT_CONSTRUCT_KEEP_NULL(
                'code', '4.1',
                'name', 'Equal remuneration',
                'lf', p.lf_equal_pay,
                'ep', p.ep_equal_pay_enforcement
            ),

            OBJECT_CONSTRUCT_KEEP_NULL(
                'code', '4.2',
                'name', 'Night work',
                'lf', p.lf_night_work,
                'ep', p.ep_night_work_enforcement
            ),

            OBJECT_CONSTRUCT_KEEP_NULL(
                'code', '4.3',
                'name', 'Dangerous jobs',
                'lf', p.lf_dangerous_jobs,
                'ep', p.ep_dangerous_jobs_enforcement
            ),

            OBJECT_CONSTRUCT_KEEP_NULL(
                'code', '4.4',
                'name', 'Economic sectors',
                'lf', p.lf_economic_sectors,
                'ep', p.ep_economic_sectors_enforcement
            )
        )
    ) f

    WHERE p.report_year = 2026
),

childcare_expected AS (

    SELECT
        c.economy,
        c.economy_code,
        c.region,
        c.income_group,
        c.report_year,
        'Childcare' AS category,

        f.value:code::STRING AS indicator_code,
        f.value:name::STRING AS indicator_name,

        TRY_TO_DOUBLE(f.value:lf::STRING)
            AS lf_indicator_score,

        TRY_TO_DOUBLE(f.value:ep::STRING)
            AS ep_indicator_score

    FROM {{ ref('stg_wbl_childcare') }} c,

    LATERAL FLATTEN(
        INPUT => ARRAY_CONSTRUCT(

            OBJECT_CONSTRUCT_KEEP_NULL(
                'code', '7.1',
                'name', 'Childcare provision',
                'lf', c.lf_childcare_provision,
                'ep', c.ep_childcare_provision_enforcement
            ),

            OBJECT_CONSTRUCT_KEEP_NULL(
                'code', '7.2',
                'name', 'Support for families',
                'lf', c.lf_family_support,
                'ep', c.ep_family_support_enforcement
            ),

            OBJECT_CONSTRUCT_KEEP_NULL(
                'code', '7.3',
                'name', 'Nonstate provider support',
                'lf', c.lf_nonstate_provider_support,
                'ep', c.ep_nonstate_support_enforcement
            ),

            OBJECT_CONSTRUCT_KEEP_NULL(
                'code', '7.4',
                'name', 'Childcare quality standards',
                'lf', c.lf_quality_standards,
                'ep', c.ep_quality_standards_enforcement
            )
        )
    ) f

    WHERE c.report_year = 2026
),

work_expected AS (

    SELECT
        w.economy,
        w.economy_code,
        w.region,
        w.income_group,
        w.report_year,
        'Work' AS category,

        f.value:code::STRING AS indicator_code,
        f.value:name::STRING AS indicator_name,

        TRY_TO_DOUBLE(f.value:lf::STRING)
            AS lf_indicator_score,

        TRY_TO_DOUBLE(f.value:ep::STRING)
            AS ep_indicator_score

    FROM {{ ref('stg_wbl_work') }} w,

    LATERAL FLATTEN(
        INPUT => ARRAY_CONSTRUCT(

            OBJECT_CONSTRUCT_KEEP_NULL(
                'code', '3.1',
                'name', 'Right to get a job',
                'lf', w.lf_right_to_get_job,
                'ep', w.ep_right_to_get_job_enforcement
            ),

            OBJECT_CONSTRUCT_KEEP_NULL(
                'code', '3.2',
                'name', 'Recruitment discrimination',
                'lf', w.lf_recruitment_discrimination,
                'ep', w.ep_recruitment_discrimination_enforcement
            ),

            OBJECT_CONSTRUCT_KEEP_NULL(
                'code', '3.3',
                'name', 'Employment discrimination',
                'lf', w.lf_gender_employment_discrimination,
                'ep', w.ep_employment_discrimination_enforcement
            ),

            OBJECT_CONSTRUCT_KEEP_NULL(
                'code', '3.4',
                'name', 'Flexible work',
                'lf', w.lf_flexible_work,
                'ep', w.ep_flexible_work_enforcement
            )
        )
    ) f

    WHERE w.report_year = 2026
),

expected AS (

    SELECT * FROM pay_expected

    UNION ALL

    SELECT * FROM childcare_expected

    UNION ALL

    SELECT * FROM work_expected
),

actual AS (

    SELECT *
    FROM {{ ref('mart_wbl_2026_indicator_details') }}

)

SELECT
    COALESCE(e.economy_code, a.economy_code)
        AS economy_code,

    COALESCE(e.category, a.category)
        AS category,

    COALESCE(e.indicator_code, a.indicator_code)
        AS indicator_code,

    e.lf_indicator_score AS expected_lf,
    a.lf_indicator_score AS actual_lf,

    e.ep_indicator_score AS expected_ep,
    a.ep_indicator_score AS actual_ep

FROM expected e

FULL OUTER JOIN actual a

    ON e.economy_code = a.economy_code
    AND e.report_year = a.report_year
    AND e.category = a.category
    AND e.indicator_code = a.indicator_code

WHERE
    -- Missing or unexpected records
    e.economy_code IS NULL
    OR a.economy_code IS NULL

    -- Economy and indicator information
    OR e.economy IS DISTINCT FROM a.economy
    OR e.region IS DISTINCT FROM a.region
    OR e.income_group IS DISTINCT FROM a.income_group
    OR e.indicator_name IS DISTINCT FROM a.indicator_name

    -- LF and EP numerical consistency
    OR e.lf_indicator_score
        IS DISTINCT FROM a.lf_indicator_score

    OR e.ep_indicator_score
        IS DISTINCT FROM a.ep_indicator_score
