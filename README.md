# Loan Default Risk Analytics — Lending Club 2007–2018

End-to-end credit-risk project on **2.26 million real consumer loans**: SQL data pipeline → risk-driver analysis → probability-of-default (PD) model → Bayesian regional estimates → expected loss and an approval policy.

## Summary
| | Result |
|---|---|
| **PD model** | Gradient boosting on 14 application features reaches **AUC 0.709 (Gini 0.418)** on an out-of-time test year, **matching Lending Club's own credit grade (AUC 0.710)** |
| **Risk separation** | Riskiest 10% of loans default at **47.8%**, safest 10% at **4.7%** |
| **Approval policy** | Rejecting the riskiest **14%** of 2015 applicants cuts the default rate from **20.2% to 16.2%** and raises realised profit from **$205 m to $266 m (+30%)** |
| **Bayesian pooling** | Partial pooling predicts next-period state default rates with **43% lower error** than raw rates (**51%** for smaller states) |

## Business question
A consumer lender has to decide **which loan applications to approve**. This project estimates each loan's **probability of default (PD)**, translates it into **expected loss (EL = PD × LGD × EAD)**, and tests how an approval cut-off would have changed defaults and profit.

## What this project shows
| Skill | Where |
|---|---|
| SQL (DuckDB): cleaning, aggregation, window functions, vintage analysis | [`sql/`](sql) |
| Exploratory analysis and data visualisation | [`notebooks/01_eda.ipynb`](notebooks/01_eda.ipynb) |
| Machine learning: logistic regression vs. gradient boosting, out-of-time validation, calibration, feature importance | [`notebooks/02_pd_model.ipynb`](notebooks/02_pd_model.ipynb) |
| Bayesian statistics: beta-binomial partial pooling with credible intervals | [`notebooks/03_bayesian_pooling.ipynb`](notebooks/03_bayesian_pooling.ipynb) |
| Credit-risk framing: PD, LGD, EAD, expected loss, approval cut-off | [`notebooks/04_expected_loss.ipynb`](notebooks/04_expected_loss.ipynb) |

## Data
Lending Club accepted loans, 2007–2018 Q4 (public dataset, 2.26 million loans).
Download instructions: [`data/README.md`](data/README.md). Raw data is not committed to the repo.

## Repo structure
```
data/        raw/ (not committed) and processed/ outputs
sql/         01_load.sql → 02_clean.sql → 03_kpis.sql
src/         load_data.py: builds the DuckDB database from the raw CSV
notebooks/   01_eda → 02_pd_model → 03_bayesian_pooling → 04_expected_loss
reports/     figures
```

## How to run
```bash
pip install -r requirements.txt
python src/load_data.py --kpis                       # builds data/processed/lending.duckdb
jupyter nbconvert --to notebook --execute --inplace notebooks/0*.ipynb   # run notebooks in order
```

---

## 1. Portfolio KPIs (SQL)
**1,348,099 finished loans** (fully paid or charged off) out of 2.26 million issued, **$19.4 bn funded**, overall **default rate 20.0%**, average interest rate 13.2%.

| Grade | Loans | Avg. interest rate | Default rate | Loss rate* |
|---|---:|---:|---:|---:|
| A | 235,193 | 7.1% | 6.0% | 3.2% |
| B | 393,102 | 10.7% | 13.4% | 7.8% |
| C | 382,323 | 14.0% | 22.4% | 14.6% |
| D | 201,657 | 17.7% | 30.4% | 21.0% |
| E | 94,192 | 21.1% | 38.4% | 27.5% |
| F | 32,306 | 24.9% | 45.1% | 33.8% |
| G | 9,326 | 27.5% | 49.7% | 37.7% |

\*Principal not repaid, minus recoveries, as % of funded amount, over the life of the loan.

- **Term:** 60-month loans default about twice as often as 36-month loans (**32.5% vs. 16.0%**), in every issue year.
- **Purpose:** small-business loans default most often (29.9%), wedding (12.4%) and car loans (14.7%) least. Debt consolidation, 58% of all loans, sits at 21.2%.

## 2. Exploratory analysis ([notebook](notebooks/01_eda.ipynb))

![Default rate and interest rate by grade](reports/figures/01_grade_default_vs_rate.png)

![36- vs 60-month loans by vintage](reports/figures/02_term_by_vintage.png)

**Borrower profile:** default rates fall from **25% (FICO 660–679) to 6% (FICO 820+)** and rise from **15% to 31%** as the debt-to-income ratio goes from under 5% to 35–40%.

![FICO and DTI](reports/figures/04_fico_dti.png)

## 3. Probability-of-default model ([notebook](notebooks/02_pd_model.ipynb))
**Setup:** train on 445,532 loans issued 2010–2014, test on **375,546 loans issued in 2015** (out-of-time, as a bank would use it). Only application data is used; Lending Club's grade and interest rate are left out and serve as the **benchmark**.

| Model (2015 test year) | AUC | Gini |
|---|---:|---:|
| Lending Club sub-grade (benchmark) | 0.710 | 0.420 |
| Logistic regression | 0.703 | 0.407 |
| **Gradient boosting** | **0.709** | **0.418** |

![ROC curves](reports/figures/06_roc_curves.png)

- **Main drivers:** loan term and FICO score by far, then loan-to-income and debt-to-income ratio. Small-business loans carry the highest risk of all purposes.
- **Calibration:** the model ranks well (4.7% defaults in the safest decile vs. 47.8% in the riskiest) but **under-predicts** risk in 2015 (riskiest decile: 40.2% predicted vs. 47.8% actual). Defaults rose from 17.0% in the training years to 20.2% in 2015, a classic case of **population drift**; in production the model would be recalibrated on recent data.

![Calibration by decile](reports/figures/07_calibration_deciles.png)

## 4. Bayesian partial pooling of state default rates ([notebook](notebooks/03_bayesian_pooling.ipynb))
Raw default rates of small states are mostly noise (Idaho and Iowa: 3 loans each in 2010–2015). A **beta-binomial model** pulls each state toward the national rate, strongly when data is thin and barely when it is rich. The fitted prior is worth **207 "virtual loans"**, and true state default rates differ with a standard deviation of **2.7 percentage points**.

![State pooling](reports/figures/09_state_pooling.png)

**Out-of-time test:** estimates from 2010–2013 loans, compared with each state's actual 2014–2015 default rate:

| States | Error, raw rates | Error, pooled | Improvement |
|---|---:|---:|---:|
| All | 3.93 pp | 2.22 pp | **43%** |
| Smaller half | 6.87 pp | 3.35 pp | **51%** |

The same method applies to bank branches, regions, new products or any small customer segment.

## 5. Expected loss and approval cut-off ([notebook](notebooks/04_expected_loss.ipynb))
- **LGD** measured on 2010–2014 defaults: **56.5%** of the funded amount is lost when a loan defaults.
- **Grades E–G lost money** in 2015 (returns of −3.9% to −10.9%), while A–C earned 4.6–6.9%.
- **Approval cut-off:** rejecting applicants in order of model PD, profit peaks when the **riskiest 14%** are rejected: default rate **20.2% → 16.2%**, realised profit **$205 m → $266 m**, return on funded amount **3.7% → 5.9%**. Rejecting more than that throws away profitable loans.
- The model-based cut-off beats a grade-based rule at its best point (**$266 m vs. about $259 m**).

![Cut-off policy](reports/figures/10_cutoff_policy.png)

---

## Limitations
- **Selection bias:** only loans with a final outcome are included. For 2016–2018 most loans were still running when the data ends, so those vintages are excluded from modelling, and 2015 slightly over-represents early outcomes.
- **Expected loss** uses one portfolio-wide LGD and EAD = funded amount; grade-specific LGD would be the next improvement.
- **Profit** ignores funding and operating costs.

## Author
**Aryan Patel**, MSc Data Science & AI, Frankfurt School of Finance & Management.
