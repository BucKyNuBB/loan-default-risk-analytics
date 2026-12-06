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
- [x] SQL cleaning + KPI queries (default rate by grade, vintage, purpose, state)
- [x] EDA notebook with 5 key charts
- [ ] PD model: logistic regression baseline vs. gradient boosting (AUC, calibration)
- [ ] Bayesian partial pooling of default rates by state
- [ ] Expected loss + approval cut-off analysis
- [ ] Dashboard + final write-up of results

## Key results

### Stage 1: portfolio KPIs (SQL)
**1,348,099 finished loans** (fully paid or charged off) out of 2.26 million issued, **$19.4 bn funded**, overall **default rate 20.0%**, average interest rate 13.2%.

**1. Lending Club's grades rank risk well.** Default rates rise step by step from grade A to G, and the interest rate rises with them.

| Grade | Loans | Avg. interest rate | Default rate | Loss rate* |
|---|---:|---:|---:|---:|
| A | 235,193 | 7.1% | 6.0% | 3.2% |
| B | 393,102 | 10.7% | 13.4% | 7.8% |
| C | 382,323 | 14.0% | 22.4% | 14.6% |
| D | 201,657 | 17.7% | 30.4% | 21.0% |
| E | 94,192 | 21.1% | 38.4% | 27.5% |
| F | 32,306 | 24.9% | 45.2% | 33.8% |
| G | 9,326 | 27.5% | 49.7% | 37.7% |

\*Principal not repaid, minus recoveries, as % of funded amount, over the life of the loan.

**2. Loan term is a major risk driver.** 60-month loans default about twice as often as 36-month loans (**32.5% vs. 16.0%**), and the gap appears in every issue year.

**3. Purpose matters.** Small-business loans default most often (29.9%), followed by moving (23.4%). Wedding (12.4%) and car loans (14.7%) default least. Debt consolidation, the purpose of 58% of all loans, sits at 21.2%.

**4. Small states give noisy default rates.** Among states with 1,500+ loans, default rates range from 13.2% (DC) to 26.1% (MS). Iowa has only 14 finished loans, so its 21.4% rate tells us almost nothing. This is the motivation for the Bayesian partial-pooling model in stage 3.

### Stage 2: exploratory analysis ([notebook](notebooks/01_eda.ipynb))

![Default rate and interest rate by grade](reports/figures/01_grade_default_vs_rate.png)

![36- vs 60-month loans by vintage](reports/figures/02_term_by_vintage.png)

**Borrower profile:** default rates fall from **25% (FICO 660–679) to 6% (FICO 820+)** and rise from **15% to 31%** as the debt-to-income ratio goes from under 5% to 35–40%.

![FICO and DTI](reports/figures/04_fico_dti.png)

**State effects:** each dot is a state; the dashed lines show the 95% range expected from random noise alone. Iowa's rate is meaningless (14 loans), but many mid-sized states fall *outside* the band, so real regional differences exist too. Separating signal from noise is the job of the Bayesian model in stage 3.

![State funnel plot](reports/figures/05_state_funnel.png)

**Caveat (selection bias):** only loans with a final outcome are included. For the 2016–2018 vintages, many loans were still running when the data ends; the finished ones are mostly early defaults and early repayments. Default rates for recent years are therefore biased and are not directly comparable with older vintages. The PD model will handle this by training on mature vintages.

## Author
**Aryan Patel**, MSc Data Science & AI, Frankfurt School of Finance & Management.
