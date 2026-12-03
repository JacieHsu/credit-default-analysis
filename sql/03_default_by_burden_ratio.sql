-- Question: How does the default rate vary by burden ratio?

WITH base AS (
        SELECT TARGET,
               AMT_ANNUITY / AMT_INCOME_TOTAL AS burden_ratio
        FROM application_train
    )
    SELECT
        CASE
            WHEN burden_ratio IS NULL THEN '0. Missing'
            WHEN burden_ratio < 0.10 THEN '1. <10%'
            WHEN burden_ratio < 0.20 THEN '2. 10-20%'
            WHEN burden_ratio < 0.30 THEN '3. 20-30%'
            ELSE '4. 30%+'
        END AS burden_group,
        COUNT(*)                  AS n_people,
        ROUND(AVG(TARGET)*100, 2) AS default_rate_pct
    FROM base
    GROUP BY burden_group
    ORDER BY burden_group;