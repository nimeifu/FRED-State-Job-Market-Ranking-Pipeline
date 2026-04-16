/* @bruin
name: staging.state_employment
type: pg.sql
materialization:
  type: table


columns:
  - name: state_code
    type: string
    checks:
      - name: not_null
  - name: date
    type: date
    checks:
      - name: not_null
  - name: employment_level
    type: float
    checks:
      - name: not_null
      - name: positive
  - name: employment_growth_yoy
    type: float

@bruin */

WITH deduped AS (
    SELECT
        state_code,
        date,
        employment_level
    FROM (
        SELECT
            state_code,
            CAST(date AS DATE) AS date,
            value AS employment_level,
            ROW_NUMBER() OVER (
                PARTITION BY state_code, date
                ORDER BY extracted_at DESC
            ) AS row_num
        FROM ingestion.state_employment
    ) sub
    WHERE row_num = 1
)
 
SELECT
    state_code,
    date,
    employment_level,
    ROUND(
        CAST(
            (employment_level - LAG(employment_level, 12) OVER (
                PARTITION BY state_code ORDER BY date
            )) / LAG(employment_level, 12) OVER (
                PARTITION BY state_code ORDER BY date
            ) * 100
        AS NUMERIC),
        2
    ) AS employment_growth_yoy
FROM deduped