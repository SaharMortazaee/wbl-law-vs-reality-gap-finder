
/*
Purpose:
Prepare detailed WBL 2026 Childcare data for analysis.

Transformations:
- Map positional RAW columns (c1-c58) to meaningful names.
- Convert numerical indicators to FLOAT.
- Preserve fractional scores and missing numeric values.
- Keep Yes/No indicators as text.
- Preserve legal references and source descriptions.
- Remove verified duplicate topic-score columns:
  c10, c39, c54.
- Keep the original RAW table unchanged.

Column mappings were verified against:
data/metadata/wbl_column_mapping.csv

LF = Legal Framework
SF = Supportive Framework
EP = Enforcement Perceptions
*/

WITH source_data AS (

    SELECT *
    FROM {{ source('wbl_raw', 'WBL_2026_CHILDCARE') }}

),

renamed AS (

    SELECT

        -- Economy information
        "c1" AS economy,
        "c2" AS economy_code,
        "c3" AS iso_code,
        "c4" AS region,
        "c5" AS income_group,
        TRY_TO_NUMBER("c6") AS report_year,


        -- Overall Childcare topic scores
        TRY_TO_DOUBLE("c7") AS lf_childcare_score,
        TRY_TO_DOUBLE("c8") AS sf_childcare_score,
        TRY_TO_DOUBLE("c9") AS ep_childcare_score,


        -- =========================================
        -- LEGAL FRAMEWORK (LF)
        -- =========================================

        -- 7.1 Childcare provision
        TRY_TO_DOUBLE("c11") AS lf_childcare_provision,

        "c12" AS lf_government_childcare,
        "c13" AS lf_government_childcare_legal_basis,

        "c14" AS lf_private_childcare,
        "c15" AS lf_private_childcare_legal_basis,

        "c16" AS lf_employer_childcare,
        "c17" AS lf_employer_childcare_legal_basis,


        -- 7.2 Support for families
        TRY_TO_DOUBLE("c18") AS lf_family_support,

        "c19" AS lf_family_financial_support,
        "c20" AS lf_family_financial_support_legal_basis,

        "c21" AS lf_family_tax_incentives,
        "c22" AS lf_family_tax_legal_basis,


        -- 7.3 Support for nonstate childcare providers
        TRY_TO_DOUBLE("c23") AS lf_nonstate_provider_support,

        "c24" AS lf_private_center_financial_support,
        "c25" AS lf_private_center_support_legal_basis,

        "c26" AS lf_private_center_tax_incentives,
        "c27" AS lf_private_center_tax_legal_basis,

        "c28" AS lf_employer_financial_support,
        "c29" AS lf_employer_support_legal_basis,

        "c30" AS lf_employer_tax_incentives,
        "c31" AS lf_employer_tax_legal_basis,


        -- 7.4 Childcare quality standards
        TRY_TO_DOUBLE("c32") AS lf_quality_standards,

        -- Caregiver-to-child ratio or maximum group size
        "c33" AS lf_caregiver_ratio_or_group_size,
        "c34" AS lf_caregiver_ratio_legal_basis,

        -- Minimum educator education or training
        "c35" AS lf_educator_training,
        "c36" AS lf_educator_training_legal_basis,

        -- Mandatory inspection or periodic reporting
        "c37" AS lf_inspection_or_reporting,
        "c38" AS lf_inspection_legal_basis,


        -- =========================================
        -- SUPPORTIVE FRAMEWORK (SF)
        -- =========================================

        -- 7.1 Public registry of childcare providers
        TRY_TO_DOUBLE("c40") AS sf_provider_registry,
        "c41" AS sf_provider_registry_source,


        -- 7.2 Application procedure for parents
        TRY_TO_DOUBLE("c42") AS sf_parent_application_procedure,
        "c43" AS sf_parent_application_source,


        -- 7.3 Application procedures for providers
        TRY_TO_DOUBLE("c44") AS sf_nonstate_application_procedure,

        "c45" AS sf_private_center_application,
        "c46" AS sf_private_center_application_source,

        "c47" AS sf_employer_application,
        "c48" AS sf_employer_application_source,


        -- 7.4 Childcare quality information
        TRY_TO_DOUBLE("c49") AS sf_quality_reporting,

        "c50" AS sf_broad_quality_reports,
        "c51" AS sf_broad_quality_reports_source,

        NULLIF(NULLIF(TRIM("c52"), '..'), '')
            AS sf_individual_provider_quality_info,

        NULLIF(NULLIF(TRIM("c53"), '..'), '')
            AS sf_individual_provider_quality_source,


        -- =========================================
        -- ENFORCEMENT PERCEPTIONS (EP)
        -- =========================================

        -- 7.1 Childcare provision
        TRY_TO_DOUBLE("c55")
            AS ep_childcare_provision_enforcement,

        -- 7.2 Support for families
        TRY_TO_DOUBLE("c56")
            AS ep_family_support_enforcement,

        -- 7.3 Support for nonstate providers
        TRY_TO_DOUBLE("c57")
            AS ep_nonstate_support_enforcement,

        -- 7.4 Childcare quality standards
        TRY_TO_DOUBLE("c58")
            AS ep_quality_standards_enforcement

    FROM source_data

)

SELECT *
FROM renamed
