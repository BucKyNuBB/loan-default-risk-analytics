-- 02_clean.sql
-- Build the modelling table: finished loans only, a clean 0/1 default flag, and tidy types.

CREATE OR REPLACE TABLE loans AS
SELECT
    id,
    loan_amnt,
    funded_amnt,
    CAST(regexp_extract(term, '(\d+)', 1) AS INTEGER)            AS term_months,
    CAST(int_rate AS DOUBLE)                                       AS int_rate,
    installment,
    grade,
    sub_grade,
    CASE
        WHEN emp_length IS NULL OR emp_length = 'n/a' THEN NULL
        WHEN emp_length LIKE '<%'                     THEN 0
        ELSE CAST(regexp_extract(emp_length, '(\d+)', 1) AS INTEGER)
    END                                                            AS emp_years,
    home_ownership,
    annual_inc,
    verification_status,
    CAST(strptime(issue_d, '%b-%Y') AS DATE)                       AS issue_date,
    EXTRACT(year FROM strptime(issue_d, '%b-%Y'))                  AS issue_year,
    purpose,
    addr_state,
    dti,
    (fico_range_low + fico_range_high) / 2.0                      AS fico,
    revol_util,
    open_acc,
    pub_rec,
    delinq_2yrs,
    total_pymnt,
    total_rec_prncp,
    recoveries,
    loan_status,
    -- target: 1 = defaulted / charged off, 0 = fully paid
    CASE
        WHEN loan_status LIKE '%Charged Off%' OR loan_status = 'Default' THEN 1
        ELSE 0
    END                                                            AS is_default
FROM loans_raw
-- keep only loans with a final outcome; "Current" / "Late" loans have no outcome yet
WHERE loan_status LIKE '%Fully Paid%'
   OR loan_status LIKE '%Charged Off%'
   OR loan_status = 'Default';
