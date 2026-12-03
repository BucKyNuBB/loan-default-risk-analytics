-- 01_load.sql
-- Load the raw Lending Club file into DuckDB, keeping only the columns this project uses.
-- {RAW_PATH} is filled in by src/load_data.py.

CREATE OR REPLACE TABLE loans_raw AS
SELECT
    id,
    loan_amnt,
    funded_amnt,
    term,
    int_rate,
    installment,
    grade,
    sub_grade,
    emp_length,
    home_ownership,
    annual_inc,
    verification_status,
    issue_d,
    loan_status,
    purpose,
    addr_state,
    dti,
    fico_range_low,
    fico_range_high,
    revol_util,
    open_acc,
    pub_rec,
    delinq_2yrs,
    total_pymnt,
    total_rec_prncp,
    recoveries
FROM read_csv_auto('{RAW_PATH}', header = true, ignore_errors = true, sample_size = -1)
-- drops the summary rows at the end of the file
WHERE loan_amnt IS NOT NULL;
