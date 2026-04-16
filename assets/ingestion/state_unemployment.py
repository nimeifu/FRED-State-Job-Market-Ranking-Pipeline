"""@bruin
name: ingestion.state_unemployment
type: python
image: python:3.11
connection: pg-default

materialization:
  type: table
  strategy: append

columns:
  - name: series_id
    type: string
  - name: state_code
    type: string
  - name: date
    type: date
  - name: value
    type: float
  - name: extracted_at
    type: string

@bruin"""

import pandas as pd
import requests
import os
import json
import time
from datetime import datetime

FRED_BASE_URL = "https://api.stlouisfed.org/fred/series/observations"

STATE_CODES = [
    "AL", "AK", "AZ", "AR", "CA", "CO", "CT", "DE", "FL", "GA",
    "HI", "ID", "IL", "IN", "IA", "KS", "KY", "LA", "ME", "MD",
    "MA", "MI", "MN", "MS", "MO", "MT", "NE", "NV", "NH", "NJ",
    "NM", "NY", "NC", "ND", "OH", "OK", "OR", "PA", "RI", "SC",
    "SD", "TN", "TX", "UT", "VT", "VA", "WA", "WV", "WI", "WY"
]


def fetch_series(series_id, api_key, start_date, end_date):
    params = {
        "series_id": series_id,
        "api_key": api_key,
        "file_type": "json",
        "observation_start": start_date,
        "observation_end": end_date,
    }

    response = requests.get(FRED_BASE_URL, params=params)
    response.raise_for_status()

    data = response.json()
    return data.get("observations", [])


def materialize():
    bruin_vars = json.loads(os.environ.get("BRUIN_VARS", "{}"))
    api_key = bruin_vars.get("fred_api_key", "")

    start_date = os.environ.get("BRUIN_START_DATE", "2023-01-01")
    end_date = os.environ.get("BRUIN_END_DATE", "2024-12-31")

    all_rows = []

    for state in STATE_CODES:
        series_id = f"{state}UR"
        print(f"Fetching {series_id}...")

        try:
            observations = fetch_series(series_id, api_key, start_date, end_date)

            for obs in observations:
                if obs["value"] != ".":  # FRED uses "." for missing data
                    all_rows.append({
                        "series_id": series_id,
                        "state_code": state,
                        "date": obs["date"],
                        "value": float(obs["value"]),
                        "extracted_at": datetime.now().strftime("%Y-%m-%d %H:%M:%S"),
                    })

            # FRED rate limit: 120 requests per minute
            time.sleep(0.6)

        except Exception as e:
            print(f"  Error fetching {series_id}: {e}")

    print(f"Total rows: {len(all_rows)}")
    return pd.DataFrame(all_rows)