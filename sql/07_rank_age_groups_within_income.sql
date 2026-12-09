-- Question: Within each major income type, which age group has the highest default rate?
-- Window function: RANK() ranks age groups separately within each income type.

WITH segment_rates AS (
    SELECT NAME_INCOME_TYPE,
           CASE
               WHEN age < 30 THEN '20-29'
               WHEN age < 40 THEN '30-39'
               WHEN age < 50 THEN '40-49'
               WHEN age < 60 THEN '50-59'
               ELSE '60+'
           END AS age_group,
           COUNT(*)                  AS n_people,
           ROUND(AVG(TARGET)*100, 2) AS default_rate_pct
    FROM analysis_clean
    WHERE NAME_INCOME_TYPE IN ('Working', 'Commercial associate', 'State servant', 'Pensioner')
    GROUP BY NAME_INCOME_TYPE, age_group
    HAVING COUNT(*) >= 1000
)
SELECT *,
       RANK() OVER (PARTITION BY NAME_INCOME_TYPE
                    ORDER BY default_rate_pct DESC) AS risk_rank
FROM segment_rates
ORDER BY NAME_INCOME_TYPE, risk_rank;