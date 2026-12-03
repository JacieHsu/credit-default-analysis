-- Question: How does the default rate vary by age group?

SELECT
    CASE
        WHEN -DAYS_BIRTH / 365 < 30 THEN '20-29'
        WHEN -DAYS_BIRTH / 365 < 40 THEN '30-39'
        WHEN -DAYS_BIRTH / 365 < 50 THEN '40-49'
        WHEN -DAYS_BIRTH / 365 < 60 THEN '50-59'
        ELSE '60+'
    END AS age_group,
    COUNT(*)                    AS n_people,
    ROUND(AVG(TARGET) * 100, 2) AS default_rate_pct
FROM application_train
GROUP BY age_group
ORDER BY age_group;