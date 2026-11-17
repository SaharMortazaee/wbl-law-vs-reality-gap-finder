
/*
Purpose:
Prepare detailed WBL 2026 Pay data for analysis.

Transformations:
- Standardize economy information column names.
- Convert numeric indicators to FLOAT.
- Preserve fractional scores and missing values.
- Keep Yes/No indicators as text.
- Rename legal-reference and supporting-source columns.
- Exclude three verified duplicate topic-score columns.
- Preserve all other RAW columns.

LF = Legal Framework
SF = Supportive Framework
EP = Enforcement Perceptions
*/

WITH source_data AS (

    SELECT *
    FROM {{ source('wbl_raw', 'WBL_2026_PAY') }}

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

        -- Overall Pay topic scores
        TRY_TO_DOUBLE("4. Pay LF Topic Score")
            AS lf_pay_score,

        TRY_TO_DOUBLE("4. Pay SF Topic Score")
            AS sf_pay_score,

        TRY_TO_DOUBLE("4. Pay EP Topic Score")
            AS ep_pay_score,

        -- ======================================
        -- LEGAL FRAMEWORK (LF)
        -- ======================================

        -- LF 4.1: Equal remuneration
        TRY_TO_DOUBLE(
            "4.1 Does the Law Mandate Equal Remuneration for Work of Equal Value?"
        ) AS lf_equal_pay,

        "Legal basis" AS lf_equal_pay_legal_basis,

        -- LF 4.2: Night work
        TRY_TO_DOUBLE(
            "4.2 Can a Woman Work at Night in the Same Way as a Man?"
        ) AS lf_night_work,

        "Legal basis.1" AS lf_night_work_legal_basis,

        -- LF 4.3: Dangerous jobs
        TRY_TO_DOUBLE(
            "4.3 Can a Woman Work in a Job Deemed Dangerous in the Same Way as a Man?"
        ) AS lf_dangerous_jobs,

        "4.3.1 Can a woman work in a job deemed hazardous in the same way as a man?"
            AS lf_hazardous_jobs,

        "Legal basis.2"
            AS lf_hazardous_jobs_legal_basis,

        "4.3.2 Can a woman work in a job deemed arduous in the same way as a man?"
            AS lf_arduous_jobs,

        "Legal basis.3"
            AS lf_arduous_jobs_legal_basis,

        "4.3.3 Can a woman work in a job deemed morally inappropriate in the same way as a man?"
            AS lf_morally_restricted_jobs,

        "Legal basis.4"
            AS lf_morally_restricted_jobs_legal_basis,

        "4.3.4 Is the law free of legal provisions that explicitly give the relevant government authority the power to restrict or prohibit women from working in jobs deemed dangerous?"
            AS lf_no_dangerous_job_restrictions,

        "Legal basis.5"
            AS lf_no_dangerous_job_restrictions_legal_basis,

        -- LF 4.4: Economic sectors
        TRY_TO_DOUBLE(
            "4.4 Can a Woman Work in Different Economic Sectors in the Same Way as a Man?"
        ) AS lf_economic_sectors,

        "4.4.1 Can a woman work in the mining sector in the same way as a man?"
            AS lf_mining,

        "Legal basis.6"
            AS lf_mining_legal_basis,

        "4.4.2 Can a woman work in the construction sector in the same way as a man?"
            AS lf_construction,

        "Legal basis.7"
            AS lf_construction_legal_basis,

        "4.4.3 Can a woman work in the manufacturing sector in the same way as a man?"
            AS lf_manufacturing,

        "Legal basis.8"
            AS lf_manufacturing_legal_basis,

        "4.4.4 Can a woman work in the agriculture sector in the same way as a man?"
            AS lf_agriculture,

        "Legal basis.9"
            AS lf_agriculture_legal_basis,

        "4.4.5 Can a woman work in the transportation sector in the same way as a man?"
            AS lf_transportation,

        "Legal basis.10"
            AS lf_transportation_legal_basis,

        "4.4.6 Can a woman work in the energy sector in the same way as a man?"
            AS lf_energy,

        "Legal basis.11"
            AS lf_energy_legal_basis,

        "4.4.7 Can a woman work in the water sector in the same way as a man?"
            AS lf_water_sector,

        "Legal basis.12"
            AS lf_water_sector_legal_basis,

        "4.4.8 Is the law free of legal provisions that explicitly give the relevant government authority the power to restrict or prohibit women from working in different economic sectors?"
            AS lf_no_sector_restrictions,

        "Legal basis.13"
            AS lf_no_sector_restrictions_legal_basis,

        -- ======================================
        -- SUPPORTIVE FRAMEWORK (SF)
        -- ======================================

        -- SF 4.1: Employment and salary data
        TRY_TO_DOUBLE(
            "4.1 Does the Government Provide Anonymized Sex-Disaggregated Data on Employment and Salaries in Different Economic Sectors?"
        ) AS sf_employment_salary_data,

        TRY_TO_DOUBLE(
            "4.1.1 Does the government publish sex-disaggregated data on employment in different economic sectors?"
        ) AS sf_employment_data,

        "Source" AS sf_employment_data_source,

        TRY_TO_DOUBLE(
            "4.1.2 Does the government publish sex-disaggregated data on salaries in different economic sectors?"
        ) AS sf_salary_data,

        "Source.1" AS sf_salary_data_source,

        -- SF 4.2: Pay transparency
        TRY_TO_DOUBLE(
            "4.2 Are There Pay Transparency Measures to Address the Pay Gap or Mechanisms to Enforce Equal Pay Legislation?"
        ) AS sf_pay_transparency,

        "4.2.1 Are there pay transparency measures in place to address the pay gap?"
            AS sf_pay_transparency_measures,

        "Source.2"
            AS sf_pay_transparency_measures_source,

        "4.2.2 Are there enforcement mechanisms to ensure compliance with equal pay legislation?"
            AS sf_equal_pay_mechanisms,

        "Source.3"
            AS sf_equal_pay_mechanisms_source,

        -- SF 4.3: Occupational safety
        TRY_TO_DOUBLE(
            "4.3 Are There Gender-sensitive Occupational Safety and Health (OSH) Public Policies Applicable to the Private Sector?"
        ) AS sf_occupational_safety,

        "Source.4" AS sf_occupational_safety_source,

        -- SF 4.4: STEM initiatives
        TRY_TO_DOUBLE(
            "4.4 Are There Government-led Initiatives Aimed at Incentivizing Women to Work in Science, Technology, Engineering, and Mathematics (STEM) Fields?"
        ) AS sf_stem_initiatives,

        "Source.5" AS sf_stem_initiatives_source,

        -- ======================================
        -- ENFORCEMENT PERCEPTIONS (EP)
        -- ======================================

        -- EP 4.1: Equal remuneration
        TRY_TO_DOUBLE(
            "4.1 In Your Opinion, To What Extent Do Public Authorities Enforce Existing Legislation Mandating Equal Remuneration for Work of Equal Value, in Practice?"
        ) AS ep_equal_pay_enforcement,

        -- EP 4.2: Night work
        TRY_TO_DOUBLE(
            "4.2 In Your Opinion, To What Extent Do Public Authorities Enforce a Woman's Right to Work at Night in the Same Way as a Man, in Practice?"
        ) AS ep_night_work_enforcement,

        -- EP 4.3: Dangerous jobs
        TRY_TO_DOUBLE(
            "4.3 In Your Opinion, To What Extent Do Public Authorities Enforce a Woman's Right to Work in a Job Deemed Dangerous in the Same Way as a Man, in Practice?"
        ) AS ep_dangerous_jobs_enforcement,

        -- EP 4.4: Economic sectors
        TRY_TO_DOUBLE(
            "4.4 In Your Opinion, To What Extent Do Public Authorities Enforce a Woman's Right to Work in Different Economic Sectors in the Same Way as a Man, in Practice?"
        ) AS ep_economic_sectors_enforcement

    FROM source_data

)

SELECT *
FROM renamed
