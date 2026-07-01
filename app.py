"""Streamlit BI layer on the dbt logistics marts in warehouse.duckdb."""
from pathlib import Path

import duckdb
import streamlit as st

ROOT = Path(__file__).resolve().parent
DB = ROOT / "warehouse.duckdb"

st.set_page_config(page_title="Delivery SLA", layout="wide")
st.title("Logistics & Delivery SLA Analytics (dbt + DuckDB)")


@st.cache_data
def q(sql):
    con = duckdb.connect(str(DB), read_only=True)
    try:
        return con.execute(sql).df()
    finally:
        con.close()


state = q("SELECT * FROM delivery_by_state ORDER BY on_time_pct")
monthly = q("SELECT * FROM monthly_sla ORDER BY purchase_month")
tot = q("""SELECT COUNT(*) orders, ROUND(100.0*AVG(on_time),1) ontime,
           ROUND(AVG(delivery_days),1) avg_days,
           ROUND(100.0*AVG(undelivered),1) und_pct
           FROM fct_orders""").iloc[0]

c = st.columns(4)
c[0].metric("Orders", f"{int(tot.orders):,}")
c[1].metric("On-time delivery", f"{tot.ontime}%")
c[2].metric("Avg delivery days", f"{tot.avg_days}")
c[3].metric("Undelivered", f"{tot.und_pct}%")

st.subheader("On-time delivery % by state (worst first)")
st.caption("States far from the SP fulfilment hub run latest — candidates for "
           "a regional warehouse or carrier SLA renegotiation.")
st.bar_chart(state.set_index("customer_state")[["on_time_pct"]])

col1, col2 = st.columns(2)
with col1:
    st.subheader("Monthly on-time SLA trend")
    st.line_chart(monthly.set_index("purchase_month")[["on_time_pct"]])
with col2:
    st.subheader("Freight economics by state")
    st.dataframe(state[["customer_state", "orders", "avg_delivery_days",
                 "avg_freight", "freight_per_100km"]],
                 width='stretch', hide_index=True)
