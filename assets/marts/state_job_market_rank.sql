/* @bruin
name: marts.state_job_market_rank
type: pg.sql
materialization:
  type: table


columns:
  - name: state_code
    type: string
    checks:
      - name: not_null
      - name: unique
  - name: job_market_score
    type: float
    checks:
      - name: not_null
      - name: non_negative

@bruin */

WITH latest_month AS (
    SELECT MAX(date) AS max_date
    FROM staging.state_unemployment
),
 
metrics AS (
    SELECT
        u.state_code,
        u.unemployment_rate,
        e.employment_level,
        e.employment_growth_yoy
    FROM staging.state_unemployment u
    JOIN staging.state_employment e
        USING (state_code, date)
    CROSS JOIN latest_month
    WHERE u.date = latest_month.max_date
      AND e.employment_growth_yoy IS NOT NULL
),
 
ranked AS (
    SELECT
        state_code,
        unemployment_rate,
        employment_level,
        employment_growth_yoy,
 
        -- Lower unemployment = better, so invert
        ROUND(CAST(
            100.0 - (PERCENT_RANK() OVER (ORDER BY unemployment_rate) * 100)
        AS NUMERIC), 1) AS unemployment_score,
 
        -- Higher growth = better
        ROUND(CAST(
            PERCENT_RANK() OVER (ORDER BY employment_growth_yoy) * 100
        AS NUMERIC), 1) AS growth_score
 
    FROM metrics
)
 
SELECT
    state_code,
    unemployment_rate,
    employment_level,
    employment_growth_yoy,
    unemployment_score,
    growth_score,
 
    ROUND(CAST(
        unemployment_score * 0.5 + growth_score * 0.5
    AS NUMERIC), 1) AS job_market_score,
 
    ROW_NUMBER() OVER (
        ORDER BY (unemployment_score * 0.5 + growth_score * 0.5) DESC
    ) AS rank
 
FROM ranked
ORDER BY rank