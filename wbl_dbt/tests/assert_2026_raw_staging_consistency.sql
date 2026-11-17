
WITH raw_2026 AS (

    SELECT *
    FROM {{ source('wbl_raw', 'WBL_ECONOMY_SCORES') }}
    WHERE TRY_TO_NUMBER("Report Year") = 2026

),

staging_2026 AS (

    SELECT *
    FROM {{ ref('stg_wbl_economy_scores') }}
    WHERE REPORT_YEAR = 2026

)

SELECT
    COALESCE(r."Economy", s.ECONOMY) AS economy,
    COALESCE(r."Economy Code", s.ECONOMY_CODE) AS economy_code,

    CASE
        WHEN r."Economy Code" IS NULL THEN 'Missing in RAW'
        WHEN s.ECONOMY_CODE IS NULL THEN 'Missing in STAGING'
        ELSE 'Score mismatch'
    END AS issue_type

FROM raw_2026 r

FULL OUTER JOIN staging_2026 s
    ON r."Economy Code" = s.ECONOMY_CODE
   AND TRY_TO_NUMBER(r."Report Year") = s.REPORT_YEAR

WHERE
    r."Economy Code" IS NULL
    OR s.ECONOMY_CODE IS NULL

    -- Overall indices
    OR TRY_TO_DOUBLE(r."I. Economy LF Index")
       IS DISTINCT FROM s.LF_INDEX
    OR TRY_TO_DOUBLE(r."II. Economy SF Index")
       IS DISTINCT FROM s.SF_INDEX
    OR TRY_TO_DOUBLE(r."III. Economy EP Index")
       IS DISTINCT FROM s.EP_INDEX

    -- Safety
    OR TRY_TO_DOUBLE(r."1. Safety LF Topic Score")
       IS DISTINCT FROM s.LF_SAFETY
    OR TRY_TO_DOUBLE(r."1. Safety SF Topic Score")
       IS DISTINCT FROM s.SF_SAFETY
    OR TRY_TO_DOUBLE(r."1. Safety EP Topic Score")
       IS DISTINCT FROM s.EP_SAFETY

    -- Mobility
    OR TRY_TO_DOUBLE(r."2. Mobility LF Topic Score")
       IS DISTINCT FROM s.LF_MOBILITY
    OR TRY_TO_DOUBLE(r."2. Mobility SF Topic Score")
       IS DISTINCT FROM s.SF_MOBILITY
    OR TRY_TO_DOUBLE(r."2. Mobility EP Topic Score")
       IS DISTINCT FROM s.EP_MOBILITY

    -- Work
    OR TRY_TO_DOUBLE(r."3. Work LF Topic Score")
       IS DISTINCT FROM s.LF_WORK
    OR TRY_TO_DOUBLE(r."3. Work SF Topic Score")
       IS DISTINCT FROM s.SF_WORK
    OR TRY_TO_DOUBLE(r."3. Work EP Topic Score")
       IS DISTINCT FROM s.EP_WORK

    -- Pay
    OR TRY_TO_DOUBLE(r."4. Pay LF Topic Score")
       IS DISTINCT FROM s.LF_PAY
    OR TRY_TO_DOUBLE(r."4. Pay SF Topic Score")
       IS DISTINCT FROM s.SF_PAY
    OR TRY_TO_DOUBLE(r."4. Pay EP Topic Score")
       IS DISTINCT FROM s.EP_PAY

    -- Marriage
    OR TRY_TO_DOUBLE(r."5. Marriage LF Topic Score")
       IS DISTINCT FROM s.LF_MARRIAGE
    OR TRY_TO_DOUBLE(r."5. Marriage SF Topic Score")
       IS DISTINCT FROM s.SF_MARRIAGE
    OR TRY_TO_DOUBLE(r."5. Marriage EP Topic Score")
       IS DISTINCT FROM s.EP_MARRIAGE

    -- Parenthood
    OR TRY_TO_DOUBLE(r."6. Parenthood LF Topic Score")
       IS DISTINCT FROM s.LF_PARENTHOOD
    OR TRY_TO_DOUBLE(r."6. Parenthood SF Topic Score")
       IS DISTINCT FROM s.SF_PARENTHOOD
    OR TRY_TO_DOUBLE(r."6. Parenthood EP Topic Score")
       IS DISTINCT FROM s.EP_PARENTHOOD

    -- Childcare
    OR TRY_TO_DOUBLE(r."7. Childcare LF Topic Score")
       IS DISTINCT FROM s.LF_CHILDCARE
    OR TRY_TO_DOUBLE(r."7. Childcare SF Topic Score")
       IS DISTINCT FROM s.SF_CHILDCARE
    OR TRY_TO_DOUBLE(r."7. Childcare EP Topic Score")
       IS DISTINCT FROM s.EP_CHILDCARE

    -- Entrepreneurship
    OR TRY_TO_DOUBLE(r."8. Entrepreneurship LF Topic Score")
       IS DISTINCT FROM s.LF_ENTREPRENEURSHIP
    OR TRY_TO_DOUBLE(r."8. Entrepreneurship SF Topic Score")
       IS DISTINCT FROM s.SF_ENTREPRENEURSHIP
    OR TRY_TO_DOUBLE(r."8. Entrepreneurship EP Topic Score")
       IS DISTINCT FROM s.EP_ENTREPRENEURSHIP

    -- Assets
    OR TRY_TO_DOUBLE(r."9. Assets LF Topic Score")
       IS DISTINCT FROM s.LF_ASSETS
    OR TRY_TO_DOUBLE(r."9. Assets SF Topic Score")
       IS DISTINCT FROM s.SF_ASSETS
    OR TRY_TO_DOUBLE(r."9. Assets EP Topic Score")
       IS DISTINCT FROM s.EP_ASSETS

    -- Pension
    OR TRY_TO_DOUBLE(r."10. Pension LF Topic Score")
       IS DISTINCT FROM s.LF_PENSION
    OR TRY_TO_DOUBLE(r."10. Pension SF Topic Score")
       IS DISTINCT FROM s.SF_PENSION
    OR TRY_TO_DOUBLE(r."10. Pension EP Topic Score")
       IS DISTINCT FROM s.EP_PENSION
