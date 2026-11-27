# Definitions and review

Source: [Olist dataset and license](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce). One order per order_id; destination joined by customer_id; items aggregated first. Calendar dates use the source's local timestamps. Eligible orders have delivered status and valid purchase, delivery and promise timestamps. Cancelled, unfinished and invalid orders stay in the fact. Same-calendar-day deliveries meet the promise. Late rate is late / eligible; median lateness uses only late orders. Month is purchase month. Stage durations are elapsed days on ordered scans. Quality counts overlap.

Independent SQL returned 96,470 eligible and 6,534 late. All 99,441 orders would dilute the rate to 6.57%. A direct item join counts 7,264 affected lines. dbt build passed six models and nine tests. Manual review found the old timestamp comparison penalized delivery on the promised calendar date. Malformed timestamp casts fail the build; input file names are fixed; the UI exposes aggregate results.

Reference: [dbt-duckdb README](https://github.com/duckdb/dbt-duckdb/blob/main/README.md), adapter setup and file-backed DuckDB; already used by this stack. [DuckDB Streamlit example](https://github.com/duckdb/duckdb-web/blob/main/_posts/2025-03-28-using-duckdb-in-streamlit.md), read-only interactive queries.

Installable design skills read directly: Damir Sokolovsky's [Unslop](https://github.com/heydamir/unslop/blob/main/skills/unslop/SKILL.md), applied to data-first hierarchy, and [Better UI](https://github.com/jakubkrehel/skills/blob/main/skills/better-ui/SKILL.md), applied to structural controls. No installer executed. Installed registry had neither; GitHub search for unlsop returned no repository. Unslop also names prose cleanup and profile-generation tools; Better UI has several copies.

## Interview walkthrough

An operations manager can prioritize frequency or reach. I joined customers to orders and aggregated items before measuring calendar-day promise misses. I independently counted deliveries from raw orders and compared the result with the warehouse. A direct join counted 730 additional late lines. São Paulo had the largest affected population, despite ranking 22nd by rate. Its transit interval merits investigation; timestamps alone cannot identify the carrier responsible.

## Resume

- Modeled 99,441 historical Olist orders in dbt and DuckDB and reconciled 6,534 late deliveries to an independent raw-order query.
- Built a two-view Streamlit dashboard comparing state-level rates and counts, identifying 1,820 late deliveries in São Paulo and quantifying a 730-line item-join overcount.


## Design and review record

The installed registry and GitHub were searched for unlsop, Unslop and Better UI. The original spelling yielded no matching repository. Unslop also refers to prose-cleaning tools and a profile generator. Better UI has upstream and vendored copies. Used the instructions directly from Damir Sokolovsky's UI-specific [Unslop skill](https://github.com/heydamir/unslop/blob/main/skills/unslop/SKILL.md) and Jakub Krehel's [Better UI skill](https://github.com/jakubkrehel/skills/blob/main/skills/better-ui/SKILL.md). Both are installable agent skills; neither required running an installer here.

Browser checks used Edge at 1366 × 950 and 390 × 844. The final captured states fit the viewport width. Tab traversal was exercised, and axe-core's text color-contrast rule reported zero violations on those states. Canvas chart labels were inspected visually; axe does not certify those labels. These checks cover the default theme. Screenshots are in reports/desktop.png and reports/mobile.png.

**CodeRabbit review pending.** Free hosted review of the unpublished diffs was authorized. Neither CodeRabbit CLI nor its VS Code extension was installed, and winget returned no package. Automatic approval review rejected the command to download the official Windows PowerShell installer for inspection with the reason “blocked by policy.” No project diff was submitted and there are no CodeRabbit findings. Local test, browser and manual findings are identified separately. [Official Windows installation and authentication](https://docs.coderabbit.ai/cli/windows).

The overview places the affected-order count beside the denominator, rate and median. Tested the drill-down tab, focused the destination selector, changed its value by keyboard and returned to the overview. The browser audit found low-contrast caption text; the revised source label passed. AppTest exercised missing and empty warehouses. The raw-order SQL explicitly omits the item join. Final real-data dbt build passed six models and nine tests. The seeded demo and Olist builds were both exercised.

## Verified change scope

Base commit `0554cf8284365bad7d0b72885b37d5bf82454e8b`. Local commands exercised: `dbt build --profiles-dir .; dbt build --profiles-dir . --vars "dataset: olist"; raw verify.sql through DuckDB; streamlit run app.py`.

- `.gitignore`
- `HANDOFF.md`
- `README.md`
- `app.py`
- `models/marts/delivery_by_state.sql`
- `models/marts/fct_orders.sql`
- `models/marts/monthly_sla.sql`
- `models/marts/quality_counts.sql`
- `models/staging/stg_order_items.sql`
- `models/staging/stg_orders.sql`
- `reports/brief.md`
- `reports/desktop.png`
- `reports/mobile.png`
- `src/get_data.py`
- `tests/eligibility.sql`
- `tests/item_grain.sql`
- `tests/reconcile.sql`
- `tests/verify_raw_orders.sql`
- `verify.sql`
