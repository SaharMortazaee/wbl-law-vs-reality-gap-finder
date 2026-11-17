
/*
Purpose:
Prepare detailed WBL 2026 Work data for analysis.

Transformations:
- Rename indicators using short, meaningful names.
- Convert numerical indicators to FLOAT.
- Preserve fractional scores and missing EP values.
- Keep Yes/No indicators as text.
- Preserve legal references and source information.
- Exclude three verified duplicate topic-score columns.
- Preserve the original RAW table.

LF = Legal Framework
SF = Supportive Framework
EP = Enforcement Perceptions
*/

WITH source_data AS (

    SELECT *
    FROM {{ source('wbl_raw', 'WBL_2026_WORK') }}

),

renamed AS (

    SELECT
        -- Economy information
        "Economy" AS economy,
        "Economy Code" AS economy_code,
        "ISO Code" AS iso_code,
        "Region" AS region,
        "Income Group" AS income_group,
        TRY_TO_NUMBER("Report Year") AS report_year,

        -- Overall Work topic scores
        TRY_TO_DOUBLE("3. Work LF Topic Score")
            AS lf_work_score,

        TRY_TO_DOUBLE("3. Work SF Topic Score")
            AS sf_work_score,

        TRY_TO_DOUBLE("3. Work EP Topic Score")
            AS ep_work_score,

        -- ======================================
        -- LEGAL FRAMEWORK (LF)
        -- ======================================

        -- LF 3.1: Right to get a job
        TRY_TO_DOUBLE(
            "3.1 Does the Law Allow Women to Get a Job in the Same Way as a Man?"
        ) AS lf_right_to_get_job,

        "Legal basis"
            AS lf_right_to_get_job_legal_basis,

        -- LF 3.2: Recruitment discrimination
        TRY_TO_DOUBLE(
            "3.2 Does the Law Prohibit Discrimination in Recruitment Based on Marital Status, Parental Status, or Age?"
        ) AS lf_recruitment_discrimination,

        "3.2.1 Does the law prohibit discrimination in recruitment based on marital status?"
            AS lf_recruitment_marital_status,

        "Legal basis.1"
            AS lf_recruitment_marital_status_legal_basis,

        "3.2.2 Does the law prohibit discrimination in recruitment based on parental status?"
            AS lf_recruitment_parental_status,

        "Legal basis.2"
            AS lf_recruitment_parental_status_legal_basis,

        "3.2.3 Does the law prohibit discrimination in recruitment based on age?"
            AS lf_recruitment_age,

        "Legal basis.3"
            AS lf_recruitment_age_legal_basis,

        -- LF 3.3: Employment discrimination
        TRY_TO_DOUBLE(
            "3.3 Does the Law Prohibit Discrimination in Employment Based on Gender?"
        ) AS lf_gender_employment_discrimination,

        "Legal basis.4"
            AS lf_gender_employment_discrimination_legal_basis,

        -- LF 3.4: Flexible work
        TRY_TO_DOUBLE(
            "3.4 Does the Law Allow Employees to Request Flexible Work?"
        ) AS lf_flexible_work,

        "3.4.1 Does the law allow employees to request flexibility regarding the time of work?"
            AS lf_flexible_work_time,

        "Legal basis.5"
            AS lf_flexible_work_time_legal_basis,

        "3.4.2 Does the law allow employees to request flexibility regarding the place of work?"
            AS lf_flexible_work_place,

        "Legal basis.6"
            AS lf_flexible_work_place_legal_basis,

        -- ======================================
        -- SUPPORTIVE FRAMEWORK (SF)
        -- ======================================

        -- SF 3.1: Complaint mechanisms
        TRY_TO_DOUBLE(
            "3.1 Does a Specialized Body Receive Complaints About Gender Discrimination in Employment?"
        ) AS sf_gender_discrimination_complaints,

        "Source"
            AS sf_gender_discrimination_complaints_source,

        -- SF 3.2: Fair recruitment awareness
        TRY_TO_DOUBLE(
            "3.2 Does the Government Provide Awareness-Raising Measures on Fair Recruitment Policies Free from Discrimination Based on Gender?"
        ) AS sf_fair_recruitment_awareness,

        "Source.1"
            AS sf_fair_recruitment_awareness_source,

        -- SF 3.3: Flexible work resources
        TRY_TO_DOUBLE(
            "3.3 Does the Government Provide Instructional Resources for the Private Sector to Adopt Flexible Work Arrangements?"
        ) AS sf_flexible_work_resources,

        "Source.2"
            AS sf_flexible_work_resources_source,

        -- SF 3.4: Women's labor market strategy
        TRY_TO_DOUBLE(
            "3.4 Does a National Government Plan or Strategy Focus on Women's Access to the Labor Market?"
        ) AS sf_women_labor_market_strategy,

        "3.4.1 Does the plan or strategy include measures to increase women’s access to the labor market?"
            AS sf_strategy_access_measures,

        "Source.3"
            AS sf_strategy_access_measures_source,

        "3.4.2 Does the plan or strategy include institutional arrangements to monitor the implementation of the plan or strategy?"
            AS sf_strategy_monitoring,

        "Source.4"
            AS sf_strategy_monitoring_source,

        "3.4.3 Does the plan or strategy provide for result targets and indicators?"
            AS sf_strategy_targets,

        "Source.5"
            AS sf_strategy_targets_source,

        -- ======================================
        -- ENFORCEMENT PERCEPTIONS (EP)
        -- ======================================

        -- EP 3.1: Right to get a job
        TRY_TO_DOUBLE(
            "3.1 In Your Opinion, To What Extent Do Public Authorities Enforce a Woman's Right to Get a Job in the Same Way as a Man, in Practice?"
        ) AS ep_right_to_get_job_enforcement,

        -- EP 3.2: Recruitment discrimination
        -- Original column name has a trailing space.
        TRY_TO_DOUBLE(
            "3.2 In Your Opinion, To What Extent Do Public Authorities Enforce Existing Legislation Prohibiting Discrimination in Recruitment Based on Marital Status, Parental Status, or Age, in Practice? "
        ) AS ep_recruitment_discrimination_enforcement,

        -- EP 3.3: Employment discrimination
        TRY_TO_DOUBLE(
            "3.3 In Your Opinion, To What Extent Do Public Authorities Enforce Existing Legislation Prohibiting Discrimination in Employment Based on Gender, in Practice?"
        ) AS ep_employment_discrimination_enforcement,

        -- EP 3.4: Flexible work
        TRY_TO_DOUBLE(
            "3.4 In Your Opinion, To What Extent Do Public Authorities Enforce Existing Legislation Allowing Employees to Request Flexible Work, in Practice?"
        ) AS ep_flexible_work_enforcement

    FROM source_data

)

SELECT *
FROM renamed
