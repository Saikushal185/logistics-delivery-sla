from pathlib import Path

import duckdb
import streamlit as st

ROOT = Path(__file__).resolve().parent
st.set_page_config(page_title="Delivery performance", layout="wide")
st.title("Delivery performance")
try:
    with duckdb.connect(str(ROOT / "warehouse.duckdb"), read_only=True) as db:
        state = db.execute(
            "select * from delivery_by_state order by count_rank, customer_state"
        ).df()
        source = db.execute("select distinct dataset from fct_orders").fetchone()
        quality = db.execute("select * from quality_counts").df()
        monthly = db.execute("select * from monthly_sla order by purchase_month").df()
        overview = db.execute(
            "select count(on_time), count(*) filter(where on_time=0), median(days_vs_estimate) filter(where on_time=0) from fct_orders"
        ).fetchone()
except duckdb.Error:
    st.error(
        "Warehouse unavailable. Build the delivery models using the README quickstart."
    )
    st.stop()
if not source or not overview[0]:
    st.info("No eligible deliveries in this build.")
    st.stop()
st.write(
    f"{'Olist public orders' if source[0] == 'olist' else 'Synthetic demo'} · All purchase months · Calendar-day delivery promise"
)
summary, drill = st.tabs(["Executive overview", "Bottleneck drill-down"])
with summary:
    eligible, late, median = overview
    for col, label, value in zip(
        st.columns(4),
        ["Late orders", "Late rate", "Eligible deliveries", "Median days late"],
        [
            f"{late:,}",
            f"{late / eligible:.2%}",
            f"{eligible:,}",
            median if median is not None else "—",
        ],
    ):
        col.metric(label, value)
    lead = state.iloc[0]
    st.write(f"Most affected destination: **{lead.customer_state}** · {lead.late:,} late among {lead.eligible:,} eligible ({lead.late_rate:.2%}).")
    st.subheader("Late rate by purchase month")
    monthly["Late rate (%)"] = 100 - monthly.on_time_pct
    st.line_chart(
        monthly, x="purchase_month", y="Late rate (%)", x_label="Purchase month"
    )
    with st.expander("Reproduce the headline from raw Olist orders"):
        st.code((ROOT / "verify.sql").read_text(), language=None)
    with st.expander("Exclusions and timestamp checks"):
        st.table(quality.T.rename(columns={0: "Orders"}))
with drill:
    st.subheader("Where are customers affected?")
    st.dataframe(
        state[
            [
                "customer_state",
                "late",
                "eligible",
                "late_rate",
                "count_rank",
                "rate_rank",
            ]
        ],
        hide_index=True,
        column_config={"late_rate": st.column_config.NumberColumn(format="percent")},
    )
    region = st.selectbox("Destination state", state.customer_state)
    row = state[state.customer_state == region].iloc[0]
    st.write(
        f"{region} · {row.late:,} late orders out of {row.eligible:,} eligible deliveries."
    )
    if row.measured_late:
        st.write(
            f"Among {row.measured_late:,} late orders with valid scans, median purchase to handoff was {row.median_handoff_days:.1f} days and median handoff to delivery was {row.median_transit_days:.1f} days."
        )
    else:
        st.info("No usable carrier handoff scans for late orders in this state.")
