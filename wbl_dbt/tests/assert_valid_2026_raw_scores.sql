
WITH raw_2026 AS (

    SELECT *
    FROM {{ source('wbl_raw', 'WBL_ECONOMY_SCORES') }}
    WHERE TRY_TO_NUMBER("Report Year") = 2026

),

unpivoted_scores AS (

    SELECT
        "Economy" AS economy,
        score_column,
        raw_value

    FROM raw_2026

    UNPIVOT INCLUDE NULLS (
        raw_value FOR score_column IN (
            "I. Economy LF Index",
            "II. Economy SF Index",
            "III. Economy EP Index",

            "1. Safety LF Topic Score",
            "1. Safety SF Topic Score",
            "1. Safety EP Topic Score",

            "2. Mobility LF Topic Score",
            "2. Mobility SF Topic Score",
            "2. Mobility EP Topic Score",

            "3. Work LF Topic Score",
            "3. Work SF Topic Score",
            "3. Work EP Topic Score",

            "4. Pay LF Topic Score",
            "4. Pay SF Topic Score",
            "4. Pay EP Topic Score",

            "5. Marriage LF Topic Score",
            "5. Marriage SF Topic Score",
            "5. Marriage EP Topic Score",

            "6. Parenthood LF Topic Score",
            "6. Parenthood SF Topic Score",
            "6. Parenthood EP Topic Score",

            "7. Childcare LF Topic Score",
            "7. Childcare SF Topic Score",
            "7. Childcare EP Topic Score",

            "8. Entrepreneurship LF Topic Score",
            "8. Entrepreneurship SF Topic Score",
            "8. Entrepreneurship EP Topic Score",

            "9. Assets LF Topic Score",
            "9. Assets SF Topic Score",
            "9. Assets EP Topic Score",

            "10. Pension LF Topic Score",
            "10. Pension SF Topic Score",
            "10. Pension EP Topic Score"
        )
    )

)

SELECT
    economy,
    score_column,
    raw_value

FROM unpivoted_scores

WHERE NULLIF(TRIM(raw_value), '') IS NOT NULL
  AND TRIM(raw_value) <> '..'
  AND TRY_TO_DOUBLE(raw_value) IS NULL
