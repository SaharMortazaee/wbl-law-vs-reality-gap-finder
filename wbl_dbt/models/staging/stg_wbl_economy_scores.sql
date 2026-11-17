
/*
Purpose:
Prepare WBL economy-level data for analysis across
the ten women's rights categories.

Transformations:
- Rename RAW columns to consistent, meaningful names.
- Convert Report Year to a numeric data type.
- Convert LF, SF, and EP index and topic scores to FLOAT.
- Preserve missing numeric values as NULL.
- Keep all available report years.
- Keep the original RAW table unchanged.

Notes:
- LF = Legal Framework
- SF = Supportive Frameworks
- EP = Enforcement Perceptions
- Topic scores use a 0–100 scale.
- EP reflects expert perceptions of enforcement.
*/

WITH source_data AS (

    SELECT *
    FROM {{ source('wbl_raw', 'WBL_ECONOMY_SCORES') }}

),

renamed AS (

    SELECT
        "Economy" AS economy,
        "Economy Code" AS economy_code,
        "ISO Code" AS iso_code,
        "Region" AS region,
        "Income Group" AS income_group,
        TRY_TO_NUMBER("Report Year") AS report_year,

        -- Legal Framework (LF)
        TRY_TO_DOUBLE("I. Economy LF Index") AS lf_index,
        TRY_TO_DOUBLE("1. Safety LF Topic Score") AS lf_safety,
        TRY_TO_DOUBLE("2. Mobility LF Topic Score") AS lf_mobility,
        TRY_TO_DOUBLE("3. Work LF Topic Score") AS lf_work,
        TRY_TO_DOUBLE("4. Pay LF Topic Score") AS lf_pay,
        TRY_TO_DOUBLE("5. Marriage LF Topic Score") AS lf_marriage,
        TRY_TO_DOUBLE("6. Parenthood LF Topic Score") AS lf_parenthood,
        TRY_TO_DOUBLE("7. Childcare LF Topic Score") AS lf_childcare,
        TRY_TO_DOUBLE("8. Entrepreneurship LF Topic Score") AS lf_entrepreneurship,
        TRY_TO_DOUBLE("9. Assets LF Topic Score") AS lf_assets,
        TRY_TO_DOUBLE("10. Pension LF Topic Score") AS lf_pension,

        -- Supportive Framework (SF)
        TRY_TO_DOUBLE("II. Economy SF Index") AS sf_index,
        TRY_TO_DOUBLE("1. Safety SF Topic Score") AS sf_safety,
        TRY_TO_DOUBLE("2. Mobility SF Topic Score") AS sf_mobility,
        TRY_TO_DOUBLE("3. Work SF Topic Score") AS sf_work,
        TRY_TO_DOUBLE("4. Pay SF Topic Score") AS sf_pay,
        TRY_TO_DOUBLE("5. Marriage SF Topic Score") AS sf_marriage,
        TRY_TO_DOUBLE("6. Parenthood SF Topic Score") AS sf_parenthood,
        TRY_TO_DOUBLE("7. Childcare SF Topic Score") AS sf_childcare,
        TRY_TO_DOUBLE("8. Entrepreneurship SF Topic Score") AS sf_entrepreneurship,
        TRY_TO_DOUBLE("9. Assets SF Topic Score") AS sf_assets,
        TRY_TO_DOUBLE("10. Pension SF Topic Score") AS sf_pension,

        -- Enforcement Perceptions (EP)
        TRY_TO_DOUBLE("III. Economy EP Index") AS ep_index,
        TRY_TO_DOUBLE("1. Safety EP Topic Score") AS ep_safety,
        TRY_TO_DOUBLE("2. Mobility EP Topic Score") AS ep_mobility,
        TRY_TO_DOUBLE("3. Work EP Topic Score") AS ep_work,
        TRY_TO_DOUBLE("4. Pay EP Topic Score") AS ep_pay,
        TRY_TO_DOUBLE("5. Marriage EP Topic Score") AS ep_marriage,
        TRY_TO_DOUBLE("6. Parenthood EP Topic Score") AS ep_parenthood,
        TRY_TO_DOUBLE("7. Childcare EP Topic Score") AS ep_childcare,
        TRY_TO_DOUBLE("8. Entrepreneurship EP Topic Score") AS ep_entrepreneurship,
        TRY_TO_DOUBLE("9. Assets EP Topic Score") AS ep_assets,
        TRY_TO_DOUBLE("10. Pension EP Topic Score") AS ep_pension

    FROM source_data

)

SELECT *
FROM renamed
