-- Purpose: Build a one-row-per-applicant analysis table for Python (Stage 2).
-- Combines application data with aggregated bureau and previous application history.

CREATE OR REPLACE TABLE analysis_base AS

WITH bureau_summary AS (
    SELECT SK_ID_CURR,
           COUNT(*)                                                  AS n_bureau_loans,
           SUM(CASE WHEN CREDIT_ACTIVE = 'Active' THEN 1 ELSE 0 END) AS n_active_bureau_loans,
           MAX(CASE WHEN CREDIT_DAY_OVERDUE > 0 THEN 1 ELSE 0 END)   AS has_overdue
    FROM bureau
    GROUP BY SK_ID_CURR
),

prev_summary AS (
    SELECT SK_ID_CURR,
           COUNT(*)                                                           AS n_prev_apps,
           SUM(CASE WHEN NAME_CONTRACT_STATUS = 'Refused' THEN 1 ELSE 0 END)  AS n_prev_refused
    FROM previous_application
    GROUP BY SK_ID_CURR
)

SELECT
    -- ID and target
    a.SK_ID_CURR,
    a.TARGET,

    -- Demographics
    a.CODE_GENDER,
    ROUND(-a.DAYS_BIRTH / 365, 1)       AS age,
    a.NAME_EDUCATION_TYPE,
    a.NAME_FAMILY_STATUS,
    a.CNT_CHILDREN,

    -- Employment and income
    a.NAME_INCOME_TYPE,
    a.OCCUPATION_TYPE,
    a.DAYS_EMPLOYED,                     -- contains an anomaly; cleaned in Stage 2
    a.AMT_INCOME_TOTAL,

    -- Loan details
    a.NAME_CONTRACT_TYPE,
    a.AMT_CREDIT,
    a.AMT_ANNUITY,
    a.AMT_ANNUITY / a.AMT_INCOME_TOTAL  AS burden_ratio,

    -- Assets
    a.FLAG_OWN_CAR,
    a.FLAG_OWN_REALTY,

    -- External credit scores
    a.EXT_SOURCE_1,
    a.EXT_SOURCE_2,
    a.EXT_SOURCE_3,

    -- Credit bureau history
    CASE WHEN b.SK_ID_CURR IS NULL THEN 0 ELSE 1 END AS has_bureau_record,
    COALESCE(b.n_bureau_loans, 0)        AS n_bureau_loans,
    COALESCE(b.n_active_bureau_loans, 0) AS n_active_bureau_loans,
    COALESCE(b.has_overdue, 0)           AS has_overdue,

    -- Previous applications at Home Credit
    COALESCE(p.n_prev_apps, 0)           AS n_prev_apps,
    COALESCE(p.n_prev_refused, 0)        AS n_prev_refused

FROM application_train a
LEFT JOIN bureau_summary b ON a.SK_ID_CURR = b.SK_ID_CURR
LEFT JOIN prev_summary   p ON a.SK_ID_CURR = p.SK_ID_CURR;