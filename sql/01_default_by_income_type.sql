-- Question: How does the default rate vary by income type?
-- Groups with fewer than 1,000 applicants are excluded.

SELECT NAME_INCOME_TYPE,
       COUNT(*)                  AS n_people,
       ROUND(AVG(TARGET)*100, 2) AS default_rate_pct
FROM application_train
GROUP BY NAME_INCOME_TYPE
HAVING COUNT(*) >= 1000
ORDER BY default_rate_pct DESC;