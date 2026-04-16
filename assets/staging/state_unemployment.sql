/* @bruin
name: staging.state_unemployment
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
  - name: unemployment_rate
    type: float
    checks:
      - name: not_null
      - name: non_negative

@bruin */

SELECT
    state_code,
    date,
    value AS unemployment_rate
FROM (
    SELECT
        state_code,
        CAST(date AS DATE) AS date,
        value,
        ROW_NUMBER() OVER (
            PARTITION BY state_code, date
            ORDER BY extracted_at DESC
        ) AS row_num
    FROM ingestion.state_unemployment
) sub
WHERE row_num = 1