# Consumer Loan Default Risk Analysis

Identifying the key drivers of consumer loan default and building a risk-tier framework to support credit approval decisions, using **SQL, Python, statistical testing, logistic regression, and Tableau**.

📊 **[Interactive Tableau Dashboard](https://public.tableau.com/views/ConsumerLoanDefaultRiskDashboard/Dashboard)**

![Dashboard preview](images/dashboard.png)

---

## Executive Summary

- **Overdue history is the strongest risk signal.** Applicants with an overdue record at other institutions default at **15.9%**, about **2x** the overall rate of 8.07%, and have **2.26x the odds** of default after controlling for other factors.
- **Younger applicants and "thin-file" applicants are riskier.** Applicants aged 20–29 default at 11.5%, and those with no credit bureau record default at 10.1%.
- **No single factor predicts default on its own** (all Cramér's V < 0.1), so factors were combined in a logistic regression model.
- **The model separates risk clearly.** The riskiest 20% of applicants account for **48.6% of all defaults**, with a default rate **10.6x** that of the safest 20%.
- **Recommendation:** use risk tiers to fast-track low-risk applicants and reduce exposure (lower amounts, collateral, shorter terms) for high-risk applicants, rather than rejecting them outright, since about 80% of the highest-risk tier still repay on time.

---

## Business Problem

Every approved loan that defaults is a direct loss for the lender. This project answers four questions:

1. Which customer segments have higher default rates?
2. How strongly does credit history (overdue records, previous refusals) relate to default?
3. Does a heavier repayment burden lead to more defaults?
4. Can a simple, interpretable model separate high-risk from low-risk applicants?

## Data

[Home Credit Default Risk](https://www.kaggle.com/c/home-credit-default-risk/data) (Kaggle): **307,511 approved consumer loans**, with an overall default rate of **8.07%**.

| Table | Rows | Description |
|---|---|---|
| `application_train` | 307,511 | One row per loan application, including the default label (`TARGET`) |
| `bureau` | 1,716,428 | Applicants' loans at other financial institutions (credit bureau) |
| `previous_application` | 1,670,214 | Applicants' previous applications at Home Credit |

> Raw data is not included in this repository due to Kaggle's competition rules. Only aggregated data is shared in `dashboard/data/`.

## Tools

| Stage | Tools |
|---|---|
| Data preparation | SQL (DuckDB) |
| Cleaning and EDA | Python (pandas, matplotlib) |
| Statistical testing | scipy (chi-square test, Welch's t-test) |
| Modeling | statsmodels, scikit-learn (logistic regression, AUC) |
| Dashboard | Tableau Public |

---

## Key Findings

### 1. Overdue history doubles default risk
![Default rate by bureau record](images/05_default_by_bureau_record.png)

- Applicants with an overdue record default at **15.9%**, about **2x** the overall rate (95% CI: roughly 14.7%–17.1%).
- Applicants with **no bureau record** ("thin-file") default at **10.1%**, while those with a clean record default at **7.6%**.
- Selection bias likely understates this effect: approved applicants with an overdue record were already screened, so the true risk may be even higher.

### 2. Default risk falls steadily with age
![Default rate by age group](images/02_default_by_age_group.png)

- Applicants aged **20–29** default at **11.5%**, compared with **4.9%** for those aged 60+.
- The decline is nearly continuous across ages, not a step change ([detail chart](images/03_default_by_age_detail.png)).
- The age effect persists within each major income type, so it is not simply explained by older applicants being pensioners (verified with a SQL window function, `RANK() OVER (PARTITION BY ...)`).

### 3. Working applicants have the highest default rate
![Default rate by income type](images/01_default_by_income_type.png)

- **Working** applicants default at **9.6%**, while **Pensioners (5.4%)** and **State servants (5.8%)** default at notably lower rates.

### 4. Previous refusal is a weaker but widespread signal
- Applicants previously refused at Home Credit default at **10.3%** vs. **7.0%** for those never refused (about 1.28x).
- This applies to about **one-third** of applicants, so it should be one factor among many rather than an automatic rejection rule.

### 5. Repayment burden shows only a weak relationship on its own
![Default rate by burden ratio](images/04_default_by_burden_ratio.png)

- Burden ratio = loan annuity ÷ annual income. Default rates range only from 7.3% to 8.8% across groups, and the pattern is not monotonic.
- However, a consistent upward effect appears once other factors are controlled for in the model (see below).

---

## Statistical Testing

| Variable | Chi-square | p-value | Cramér's V |
|---|---|---|---|
| Age group | 1,786.4 | < 0.001 | 0.076 |
| Income type | 1,220.8 | < 0.001 | 0.063 |
| Previous refusal | 1,014.1 | < 0.001 | 0.057 |
| Bureau overdue record | 601.2 | < 0.001 | 0.044 |
| Burden ratio | 96.1 | < 0.001 | 0.018 |

- All relationships are statistically significant, but with over 300,000 applicants even small differences become significant, so **effect sizes (Cramér's V)** were used to compare strength.
- All effect sizes are weak (< 0.1): no single variable can predict default on its own.
- The overdue record ranks low in Cramér's V despite doubling the default rate, because it applies to only about 1% of applicants.
- Defaulters are on average **3.4 years younger** than applicants who repaid (40.8 vs. 44.2; Welch's t-test, p < 0.001).

---

## Model Results

### Model 1: Drivers of default (interpretable logistic regression)
Odds ratios show the effect of each factor **holding all other variables constant**. All effects are significant (p < 0.001).

| Factor | Odds ratio | Interpretation |
|---|---|---|
| Overdue record at other institutions | 2.26 | More than double the odds of default |
| Previous refusal | 1.57 | 57% higher odds |
| Burden ratio (per +10 percentage points) | 1.09 | 9% higher odds; 40% vs. 10% burden ≈ 29% higher odds |
| Years employed (per year) | 0.96 | About 35% lower odds over 10 years |
| Age (per 10 years) | 0.84 | 16% lower odds per decade |
| Bureau record without overdue (vs. no record) | 0.77 | 23% lower odds than thin-file applicants |
| Commercial associate (vs. Working) | 0.75 | 25% lower odds |
| State servant (vs. Working) | 0.66 | 34% lower odds |
| Pensioner (vs. Working) | 0.58 | 42% lower odds, even after controlling for age |

- Burden ratio becomes a consistent risk factor once other variables are controlled for, supporting the hypothesis that approved high-burden applicants have other favorable characteristics.
- Gender and marital status were excluded for fairness and regulatory reasons.

### Model 2: Predictive performance
| Model | Test AUC |
|---|---|
| Model 1: business factors only | 0.633 |
| Model 2: + external credit scores | 0.737 |

- Train and test AUC are very close for both models, so there is no sign of overfitting.
- AUC was used instead of accuracy: predicting "no default" for everyone would already reach about 92% accuracy while catching zero defaulters.

![ROC curve](images/06_roc_curve.png)

### Risk tiers
Applicants in the 30% hold-out test set were split into five equal-sized tiers by predicted probability of default.

![Default rate by risk tier](images/07_default_rate_by_risk_tier.png)

| Tier | Default rate | Suggested approach |
|---|---|---|
| 1 (lowest) | 1.85% | Fast-track approval |
| 2 | 3.67% | Fast-track approval |
| 3 | 5.76% | Standard review |
| 4 | 9.48% | Enhanced review; consider risk-based pricing |
| 5 (highest) | 19.60% | Reduce exposure (lower amount, collateral or guarantor, shorter term); decline only when risk remains too high |

- Tier 5 contains **48.6% of all defaulters** while representing only 20% of applicants.
- Tier 5 should not be declined outright: about 80% of these applicants still repay on time.

---

## Limitations

- **Selection bias (reject inference):** the data only includes approved loans; outcomes for rejected applicants are unknown.
- **Correlation, not causation:** all findings describe associations.
- **Explainability:** external credit scores are a black box. Lenders must be able to explain the main reasons for an adverse decision, so the interpretable Model 1 remains important.
- **Tier cutoffs:** equal-sized tiers are used for illustration. In practice, cutoffs should be set by comparing expected loss (probability of default × loss given default × exposure) with expected interest income.
- **Generalizability:** the data comes from one lender in a specific market and period; the model should be validated before use elsewhere and monitored after deployment.

---

## Data Cleaning

| Issue | Rows affected | Decision | Reason |
|---|---|---|---|
| `DAYS_EMPLOYED` = 365243 (≈1,000 years) | 55,374 | Flagged and replaced with NaN | Mainly represents pensioners, who default at 5.40% vs. 8.66% for others; the rows carry information, so they are kept |
| Missing `AMT_ANNUITY` | 12 | Dropped | Very few rows; burden ratio cannot be calculated |
| `CODE_GENDER` = "XNA" | 4 | Dropped | Invalid category with too few rows to analyze |
| Missing `OCCUPATION_TYPE` (31.35%) | 96,391 | Filled with "Unknown" | Applicants without an occupation default at 6.51% vs. 8.79%; missingness is informative |
| Missing `EXT_SOURCE_1/2/3` | — | Median imputation (from training data only) + missing flags | Avoids dropping rows while letting the model learn from missingness, without data leakage |

Final dataset: **307,495 rows** (16 rows removed).

---

## Project Structure

```
credit-default-analysis/
├── notebooks/
│   ├── 00_load_data.ipynb            # Load CSV files into DuckDB
│   ├── 01_sql_eda.ipynb              # SQL exploration (Findings 1–5)
│   ├── 02_cleaning_eda.ipynb         # Data cleaning and visualizations
│   ├── 03_statistical_tests.ipynb    # Chi-square tests and t-test
│   ├── 04_logistic_regression.ipynb  # Models, AUC, risk tiers
│   └── 05_dashboard_data.ipynb       # Aggregated data for Tableau
├── sql/                              # Standalone SQL queries
├── images/                           # Charts used in this README
├── dashboard/                        # Tableau workbook and aggregated data
├── requirements.txt
└── README.md
```

## How to Reproduce

1. Download `application_train.csv`, `bureau.csv`, `previous_application.csv`, and `HomeCredit_columns_description.csv` from [Kaggle](https://www.kaggle.com/c/home-credit-default-risk/data) and place them in `data/raw/`.
2. Install the required packages:
   ```bash
   python -m pip install -r requirements.txt
   ```
3. Run the notebooks in order, from `00_load_data.ipynb` to `05_dashboard_data.ipynb`.

---

## Author

**[Jui-Chin, Hsu]** · [LinkedIn](https://www.linkedin.com/in/jui-chin-hsu/) · [Tableau Public](https://public.tableau.com/app/profile/jui.chin.hsu)
