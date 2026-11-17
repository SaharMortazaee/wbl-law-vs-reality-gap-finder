
WITH scores AS (

    SELECT *
    FROM {{ ref('stg_wbl_economy_scores') }}
    WHERE report_year = 2026

),

unpivoted AS (

    SELECT
        economy,
        score_column,
        score_value
    FROM scores
    UNPIVOT INCLUDE NULLS (
        score_value FOR score_column IN (
            LF_INDEX, SF_INDEX, EP_INDEX,
            LF_SAFETY, SF_SAFETY, EP_SAFETY,
            LF_MOBILITY, SF_MOBILITY, EP_MOBILITY,
            LF_WORK, SF_WORK, EP_WORK,
            LF_PAY, SF_PAY, EP_PAY,
            LF_MARRIAGE, SF_MARRIAGE, EP_MARRIAGE,
            LF_PARENTHOOD, SF_PARENTHOOD, EP_PARENTHOOD,
            LF_CHILDCARE, SF_CHILDCARE, EP_CHILDCARE,
            LF_ENTREPRENEURSHIP, SF_ENTREPRENEURSHIP, EP_ENTREPRENEURSHIP,
            LF_ASSETS, SF_ASSETS, EP_ASSETS,
            LF_PENSION, SF_PENSION, EP_PENSION
        )
    )

)

SELECT *
FROM unpivoted
WHERE score_value < 0
   OR score_value > 100
