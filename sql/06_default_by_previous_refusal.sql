-- Question: How does the default rate vary by previous refusal?

SELECT 
    CASE
        WHEN n_prev_refused > 0 THEN '1. been refused'
        ELSE '0. no refused record'
    END AS be_refused_group,
    COUNT(*)                    AS n_people,
    ROUND(AVG(target) * 100, 2) AS default_rate_pct
FROM analysis_base
GROUP BY be_refused_group
ORDER BY be_refused_group;