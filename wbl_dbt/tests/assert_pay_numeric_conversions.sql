
/*
Test: Pay numeric conversion integrity

Check that the original numeric fields contain
only valid numbers or accepted missing values.

The test fails if a non-missing source value
cannot be converted to a number.
*/

WITH raw_rows AS (

    SELECT
        OBJECT_CONSTRUCT_KEEP_NULL(*) AS row_data

    FROM {{ source('wbl_raw', 'WBL_2026_PAY') }}

),

raw_values AS (

    SELECT
        f.key AS column_name,
        TRIM(f.value::VARCHAR) AS column_value,
        IS_NULL_VALUE(f.value) AS is_json_null

    FROM raw_rows,
    LATERAL FLATTEN(INPUT => row_data) f

)

SELECT
    column_name,
    column_value,
    COUNT(*) AS invalid_value_count

FROM raw_values

WHERE column_name IN (

    -- Overall topic scores
    '4. Pay LF Topic Score',
    '4. Pay SF Topic Score',
    '4. Pay EP Topic Score',

    -- Legal Framework
    '4.1 Does the Law Mandate Equal Remuneration for Work of Equal Value?',
    '4.2 Can a Woman Work at Night in the Same Way as a Man?',
    '4.3 Can a Woman Work in a Job Deemed Dangerous in the Same Way as a Man?',
    '4.4 Can a Woman Work in Different Economic Sectors in the Same Way as a Man?',

    -- Supportive Framework
    '4.1 Does the Government Provide Anonymized Sex-Disaggregated Data on Employment and Salaries in Different Economic Sectors?',
    '4.1.1 Does the government publish sex-disaggregated data on employment in different economic sectors?',
    '4.1.2 Does the government publish sex-disaggregated data on salaries in different economic sectors?',
    '4.2 Are There Pay Transparency Measures to Address the Pay Gap or Mechanisms to Enforce Equal Pay Legislation?',
    '4.3 Are There Gender-sensitive Occupational Safety and Health (OSH) Public Policies Applicable to the Private Sector?',
    '4.4 Are There Government-led Initiatives Aimed at Incentivizing Women to Work in Science, Technology, Engineering, and Mathematics (STEM) Fields?',

    -- Enforcement Perceptions
    '4.1 In Your Opinion, To What Extent Do Public Authorities Enforce Existing Legislation Mandating Equal Remuneration for Work of Equal Value, in Practice?',
    '4.2 In Your Opinion, To What Extent Do Public Authorities Enforce a Woman''s Right to Work at Night in the Same Way as a Man, in Practice?',
    '4.3 In Your Opinion, To What Extent Do Public Authorities Enforce a Woman''s Right to Work in a Job Deemed Dangerous in the Same Way as a Man, in Practice?',
    '4.4 In Your Opinion, To What Extent Do Public Authorities Enforce a Woman''s Right to Work in Different Economic Sectors in the Same Way as a Man, in Practice?'
)

AND is_json_null = FALSE
AND column_value IS NOT NULL
AND column_value NOT IN ('', '..')
AND TRY_TO_DOUBLE(column_value) IS NULL

GROUP BY
    column_name,
    column_value
