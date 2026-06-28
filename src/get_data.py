"""Generate an Olist-style e-commerce logistics dataset.

Models the public **Olist Brazilian E-Commerce** schema (orders +
order_items): order timestamps (purchase / delivered / estimated), customer
state, freight value, product category, and a delivery distance proxy. Swap in
the real Olist CSVs (olist_orders_dataset.csv, olist_order_items_dataset.csv)
and the dbt models work unchanged. Seeded and reproducible, with realistic
delays so on-time-delivery and SLA analysis have signal.
"""
from pathlib import Path

import numpy as np
import pandas as pd

DATA = Path(__file__).resolve().parents[1] / "data"
STATES = ["SP", "RJ", "MG", "RS", "PR", "SC", "BA", "DF", "GO", "PE", "CE", "PA"]
# farther/under-served states tend to run later
STATE_DELAY = {"SP": -2, "RJ": 0, "MG": 1, "RS": 2, "PR": 1, "SC": 2,
               "BA": 4, "DF": 1, "GO": 2, "PE": 5, "CE": 5, "PA": 7}
CATS = ["bed_bath_table", "health_beauty", "sports_leisure", "furniture",
        "computers_accessories", "housewares", "watches_gifts", "toys"]


def main(seed=8, n_orders=40000):
    DATA.mkdir(exist_ok=True)
    rng = np.random.default_rng(seed)
    start = pd.Timestamp("2023-01-01")
    orders, items = [], []
    for oid in range(n_orders):
        state = rng.choice(STATES, p=np.array(
            [.32, .13, .12, .07, .07, .06, .05, .04, .03, .04, .04, .03]))
        purchase = start + pd.Timedelta(hours=int(rng.integers(0, 600 * 24)))
        # carrier promises ~ 12 days; actual depends on state + noise
        est_days = int(rng.integers(8, 18))
        actual_days = max(1, est_days + STATE_DELAY[state]
                          + int(rng.normal(0, 4)))
        delivered = purchase + pd.Timedelta(days=actual_days)
        estimated = purchase + pd.Timedelta(days=est_days)
        # ~3% never delivered (still open)
        if rng.random() < 0.03:
            delivered = pd.NaT
        orders.append((f"o{oid}", state, purchase, delivered, estimated))
        for _ in range(1 + rng.poisson(0.4)):
            dist = float(np.clip(rng.normal(600 + STATE_DELAY[state] * 120, 250),
                                 20, 3000))
            freight = round(8 + dist * 0.025 * rng.uniform(0.8, 1.4), 2)
            items.append((f"o{oid}", rng.choice(CATS),
                          round(float(rng.gamma(2, 40)), 2), freight,
                          round(dist, 1)))
    pd.DataFrame(orders, columns=["order_id", "customer_state",
                 "order_purchase_ts", "order_delivered_ts",
                 "order_estimated_delivery_ts"]).to_csv(
        DATA / "orders.csv", index=False)
    pd.DataFrame(items, columns=["order_id", "product_category", "price",
                 "freight_value", "distance_km"]).to_csv(
        DATA / "order_items.csv", index=False)
    print(f"Wrote {n_orders:,} orders and {len(items):,} items to {DATA}  "
          f"[synthetic, Olist schema]")


if __name__ == "__main__":
    main()
