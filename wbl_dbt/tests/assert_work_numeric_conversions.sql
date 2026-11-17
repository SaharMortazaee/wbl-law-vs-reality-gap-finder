
-- Test: Detect unexpected nonnumeric RAW values.
-- Missing values ('..', empty strings, NULL) are allowed.
-- Expected result: 0 rows.

WITH raw_numeric_fields AS (

    SELECT
        "Economy" AS economy,

        OBJECT_CONSTRUCT_KEEP_NULL(

            -- Report year
            'report_year',
            "Report Year",

            -- Overall topic scores
            'lf_work_score',
            "3. Work LF Topic Score",

            'sf_work_score',
            "3. Work SF Topic Score",

            'ep_work_score',
            "3. Work EP Topic Score",

            -- Legal Framework
            'lf_right_to_get_job',
            "3.1 Does the Law Allow Women to Get a Job in the Same Way as a Man?",

            'lf_recruitment_discrimination',
            "3.2 Does the Law Prohibit Discrimination in Recruitment Based on Marital Status, Parental Status, or Age?",

            'lf_gender_employment_discrimination',
            "3.3 Does the Law Prohibit Discrimination in Employment Based on Gender?",

            'lf_flexible_work',
            "3.4 Does the Law Allow Employees to Request Flexible Work?",

            -- Supportive Framework
            'sf_gender_discrimination_complaints',
            "3.1 Does a Specialized Body Receive Complaints About Gender Discrimination in Employment?",

            'sf_fair_recruitment_awareness',
            "3.2 Does the Government Provide Awareness-Raising Measures on Fair Recruitment Policies Free from Discrimination Based on Gender?",

            'sf_flexible_work_resources',
            "3.3 Does the Government Provide Instructional Resources for the Private Sector to Adopt Flexible Work Arrangements?",

            'sf_women_labor_market_strategy',
            "3.4 Does a National Government Plan or Strategy Focus on Women's Access to the Labor Market?",

            -- Enforcement Perceptions
            'ep_right_to_get_job_enforcement',
            "3.1 In Your Opinion, To What Extent Do Public Authorities Enforce a Woman's Right to Get a Job in the Same Way as a Man, in Practice?",

            'ep_recruitment_discrimination_enforcement',
            "3.2 In Your Opinion, To What Extent Do Public Authorities Enforce Existing Legislation Prohibiting Discrimination in Recruitment Based on Marital Status, Parental Status, or Age, in Practice? ",

            'ep_employment_discrimination_enforcement',
            "3.3 In Your Opinion, To What Extent Do Public Authorities Enforce Existing Legislation Prohibiting Discrimination in Employment Based on Gender, in Practice?",

            'ep_flexible_work_enforcement',
            "3.4 In Your Opinion, To What Extent Do Public Authorities Enforce Existing Legislation Allowing Employees to Request Flexible Work, in Practice?"

        ) AS numeric_fields

    FROM {{ source('wbl_raw', 'WBL_2026_WORK') }}

),

column_values AS (

    SELECT
        r.economy,
        f.key::STRING AS column_name,

        IFF(
            IS_NULL_VALUE(f.value),
            NULL,
            f.value::STRING
        ) AS raw_value

    FROM raw_numeric_fields r,
         LATERAL FLATTEN(INPUT => r.numeric_fields) f

)

SELECT
    economy,
    column_name,
    raw_value

FROM column_values

WHERE raw_value IS NOT NULL
  AND TRIM(raw_value) NOT IN ('', '..')
  AND TRY_TO_DOUBLE(raw_value) IS NULL
