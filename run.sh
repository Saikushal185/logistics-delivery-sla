#!/usr/bin/env bash
# Generate Olist-style data, build dbt warehouse, run data tests.
set -e
cd "$(dirname "$0")"
export DBT_PROFILES_DIR="$PWD"
python3 src/get_data.py
dbt build
echo "Done. BI dashboard: streamlit run app.py"
