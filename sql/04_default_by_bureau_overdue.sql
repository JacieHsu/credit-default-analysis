-- Question: How does the default rate vary by overdue record?

WITH bureau_summary AS (
    SELECT SK_ID_CURR,
        COUNT(*) AS n_bureau_loans,
        MAX(CASE WHEN CREDIT_DAY_OVERDUE > 0 THEN 1 ELSE 0 END) AS has_overdue
        FROM bureau
        GROUP BY SK_ID_CURR
    )
SELECT
    CASE
        WHEN b.SK_ID_CURR IS NULL THEN '1. No bureau record'
        WHEN b.has_overdue = 1    THEN '3. Has overdue'
        ELSE '2. No overdue'
    END AS bureau_group,
    COUNT(*)                    AS n_people,
    ROUND(AVG(a.TARGET)*100, 2) AS default_rate_pct
FROM application_train a
LEFT JOIN bureau_summary b ON a.SK_ID_CURR = b.SK_ID_CURR
GROUP BY bureau_group
ORDER BY bureau_group;