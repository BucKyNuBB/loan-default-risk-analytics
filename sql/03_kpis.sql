-- 03_kpis.sql
-- Headline portfolio KPIs. Each query ends with ';' and is run separately by src/load_data.py --kpis.

-- 1. Portfolio overview
SELECT
    COUNT(*)                                   AS loans,
    ROUND(SUM(funded_amnt) / 1e9, 2)           AS funded_bn_usd,
    ROUND(AVG(is_default) * 100, 2)            AS default_rate_pct,
    ROUND(AVG(int_rate), 2)                    AS avg_int_rate_pct
FROM loans;

-- 2. Default rate and loss rate by grade: does the price (interest rate) match the risk?
SELECT
    grade,
    COUNT(*)                                                           AS loans,
    ROUND(AVG(int_rate), 2)                                            AS avg_int_rate_pct,
    ROUND(AVG(is_default) * 100, 2)                                    AS default_rate_pct,
    -- realised loss = principal not repaid minus recoveries, as % of funded amount
    ROUND(SUM(CASE WHEN is_default = 1
                   THEN funded_amnt - total_rec_prncp - recoveries ELSE 0 END)
          / SUM(funded_amnt) * 100, 2)                                 AS loss_rate_pct
FROM loans
GROUP BY grade
ORDER BY grade;

-- 3. Vintage analysis: default rate by issue year and term
SELECT
    issue_year,
    term_months,
    COUNT(*)                            AS loans,
    ROUND(AVG(is_default) * 100, 2)     AS default_rate_pct
FROM loans
GROUP BY issue_year, term_months
ORDER BY issue_year, term_months;

-- 4. Loan purpose ranked by default rate (window function)
SELECT
    purpose,
    COUNT(*)                                                    AS loans,
    ROUND(AVG(is_default) * 100, 2)                             AS default_rate_pct,
    RANK() OVER (ORDER BY AVG(is_default) DESC)                 AS risk_rank
FROM loans
GROUP BY purpose
HAVING COUNT(*) >= 1000
ORDER BY risk_rank;

-- 5. Default rate by state: small states have noisy rates (input for the Bayesian pooling notebook)
SELECT
    addr_state,
    COUNT(*)                            AS loans,
    SUM(is_default)                     AS defaults,
    ROUND(AVG(is_default) * 100, 2)     AS default_rate_pct
FROM loans
GROUP BY addr_state
ORDER BY loans;
