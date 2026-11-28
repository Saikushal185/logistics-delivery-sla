# Where should delivery operations investigate first?

**São Paulo had 1,820 late deliveries out of 40,494 eligible orders (4.49%)**. It accounted for the largest number of affected orders. Alagoas had the highest rate (85/397, 21.41%). These are historical Olist results.

**Acceptance test** Build from the three raw CSVs, open the overview, then run the independent raw-order SQL below. Both return **6,534 late / 96,470 eligible (6.77%)**. Counting item rows would report **7,264** late.

[Watch the 21-second demo — Compare late-order count and late rate by state](reports/demo.mp4)

Music excerpt from “Happy Beats / Business Moves, Vol. 1” by [Sascha Ende](https://ende.app/), trimmed and mixed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).

![Delivery overview](reports/desktop.png)

## Reproduce

From this repository with Python 3.12, activate a virtual environment and run:

```sh
pip install -r requirements.txt
curl -L https://www.kaggle.com/api/v1/datasets/download/olistbr/brazilian-ecommerce -o olist.zip
python -m zipfile -e olist.zip raw
dbt build --profiles-dir . --vars "dataset: olist"
python -c "import duckdb,pathlib; print(duckdb.connect().execute(pathlib.Path('verify.sql').read_text()).fetchall())"
streamlit run app.py
```

For the seeded demo, run `python src/get_data.py` then `dbt build --profiles-dir .` and restart Streamlit. The demo lacks carrier scans. See [operations brief](reports/brief.md) and [technical handoff](HANDOFF.md).
