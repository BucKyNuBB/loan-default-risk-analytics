# Loan Default Risk Analytics — Lending Club 2007–2018

> **Status: work in progress.** Building in public. Results below get filled in as each stage is finished.

## Business question
A consumer lender has to decide **which loan applications to approve and at what price**.
This project estimates each loan's **probability of default (PD)**, translates it into **expected loss (EL = PD × LGD × EAD)**, and tests how different approval cut-offs would change the portfolio's default rate and profit.

## What this project shows
| Skill | Where |
|---|---|
| SQL (DuckDB): cleaning, joins, window functions, cohort/vintage analysis | `sql/` |
| Python: pandas, scikit-learn (logistic regression, gradient boosting) | `notebooks/02_pd_model.ipynb` |
| Bayesian multilevel model: default rates by US state with partial pooling | `notebooks/03_bayesian_pooling.ipynb` |
| Credit-risk framing: PD, LGD, EAD, expected loss, approval policy | `notebooks/04_expected_loss.ipynb` |
| Reporting: dashboard of portfolio KPIs | `reports/` |

## Data
Lending Club accepted loans, 2007–2018 Q4 (public dataset, ~2.2 million loans).
Download instructions: [`data/README.md`](data/README.md). Raw data is not committed to the repo.

## Repo structure
```
data/        raw/ (not committed) and processed/ outputs
sql/         01_load.sql → 02_clean.sql → 03_kpis.sql
src/         load_data.py: builds the DuckDB database from the raw CSV
notebooks/   01_eda → 02_pd_model → 03_bayesian_pooling → 04_expected_loss
reports/     figures and dashboard
```

## How to run
```bash
pip install -r requirements.txt
python src/load_data.py          # builds data/processed/lending.duckdb
python src/load_data.py --kpis   # also prints the headline KPI tables
```

## Roadmap
- [x] Repo setup, data loading in DuckDB
- [ ] SQL cleaning + KPI queries (default rate by grade, vintage, purpose, state)
- [ ] EDA notebook with 5–6 key charts
- [ ] PD model: logistic regression baseline vs. gradient boosting (AUC, calibration)
- [ ] Bayesian partial pooling of default rates by state
- [ ] Expected loss + approval cut-off analysis
- [ ] Dashboard + final write-up of results

## Key results
_Filled in as stages are completed._

## Author
**Aryan Patel**, MSc Data Science & AI, Frankfurt School of Finance & Management.
