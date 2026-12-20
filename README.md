# TheLook Advanced: a LookML semantic layer for e-commerce analytics

An advanced LookML project on BigQuery that models Google's public
`thelook_ecommerce` dataset: orders, customers, products, inventory and web
events. It covers the full semantic-layer toolkit (reusable metrics, derived
tables, row- and column-level security, dynamic fields, data tests, dashboards),
organised so each technique is easy to find.

> **Project status (please read).**
> The project was written without access to a licensed Looker instance, so it has **not yet been
> validated in Looker** (*Validate LookML*, data tests and dashboards have not been run).
> What has been done: a static consistency check of all 20 LookML files (balanced braces,
> `;;` terminators, every `${field}` reference resolving to a defined field, every `set`
> reference defined), and the core metric logic was re-implemented in plain SQL and run on
> BigQuery against the real dataset (section 2). Expect a few small fixes on first validation.
> Two kinds of images appear below, and neither is a Looker screenshot:
> **layout schematics** generated from the dashboard files (no data), and **charts of real
> results** computed with BigQuery SQL (the data the dashboards are built to show).

## Contents

1. [What this demonstrates](#1-what-this-demonstrates)
2. [Dashboards](#2-dashboards)
3. [Architecture](#3-architecture)
4. [Design decisions](#4-design-decisions)
5. [Feature map](#5-feature-map)
6. [Setup](#6-setup)
7. [Reproducing the dashboard numbers without Looker](#7-reproducing-the-dashboard-numbers-without-looker)
8. [Known limitations and next steps](#8-known-limitations-and-next-steps)

---

## 1. What this demonstrates

| Area | What is in the project |
|---|---|
| **Semantic layer design** | 7 base views, one fact table (`order_items`), consistent metric definitions (revenue, AOV, return rate, margin) defined once and reused by every dashboard |
| **Derived tables** | Native derived table with window functions, a PDT stacked on another PDT (RFM), a cohort-retention PDT, a sessionised-clickstream PDT with BigQuery partitioning and clustering |
| **Performance** | Datagroups tied to data arrival, aggregate awareness (`aggregate_table`), `always_filter`, partitioned and clustered PDTs |
| **Security and governance** | Column-level access grants, PII masking driven by a user attribute, row-level security with `access_filter` |
| **Reusability** | Abstract base explore (`extension: required`), refinements (`view: +name`) to separate base logic from cross-view and dynamic logic, project constants |
| **Dynamic analytics** | Parameter-driven metric and timeframe switcher, period-over-period comparison built with Liquid |
| **Quality** | 7 LookML data tests (uniqueness, accepted values, ranges, retention bounded by 100%) |
| **Delivery** | 2 LookML dashboards (19 tiles) with cross-filtering, linked filters and conditional formatting |

---

## 2. Dashboards

### Executive Overview
Revenue, orders, AOV and return rate; a trend tile driven by the **Trend Metric** and
**Trend Timeframe** filters (the `dynamic_metric` and `dynamic_created` fields); mix by traffic
source, category and US state; top brands.

![Executive Overview layout](docs/images/executive_overview_layout.png)

| Tile | LookML fields | Technique shown |
|---|---|---|
| KPI row | `total_sale_price`, `order_count`, `average_order_value`, `return_rate` | Metrics defined once in the view |
| Trend | `dynamic_created`, `dynamic_metric` | `parameter` + Liquid, `label_from_parameter` |
| Traffic source | `users.traffic_source`, `total_sale_price` | Join across `order_items` and `users` |
| Categories, brands | `products.category`, `products.brand`, `return_rate`, `average_days_to_ship` | Duration dimension groups |
| US state map | `users.state` with `map_layer_name: us_states` | Geo choropleth |

### Customer Insights
Customer base, repeat rate, lifetime revenue and recency; **RFM segments**, revenue concentration
by value segment, new customers per month, the web funnel and a **cohort retention** heatmap.

![Customer Insights layout](docs/images/customer_insights_layout.png)

| Tile | LookML fields | Technique shown |
|---|---|---|
| Repeat rate, lifetime revenue | `user_order_facts.*` | Native derived table with `derived_column` |
| RFM segments | `customer_rfm.rfm_segment` | PDT built on another PDT (`${user_order_facts.SQL_TABLE_NAME}`) |
| Value segments | `user_order_facts.value_segment` | `PERCENT_RANK()` window plus `case` dimension |
| Web funnel | `sessions.*` funnel measures | Sessionised events PDT, funnel rates |
| Cohort heatmap | `cohort_retention.retention_rate` pivoted on months since first order | Correct ratio-of-sums measure at any grain |
| Top customers | `users.customer_label`, `users.full_name` | PII-masked name, safe customer label |

> Both dashboards are LookML dashboard files, so they live in version control with the model
> instead of being clicked together in the UI.

### Results on the real data

The charts below show what the dashboard tiles compute, using the data from
`bigquery-public-data.thelook_ecommerce`. They were produced by running the SQL in
[`docs/sql/dashboard_tile_queries.sql`](docs/sql/dashboard_tile_queries.sql) in BigQuery on
2026-12-20 (the raw results are in [`docs/data/`](docs/data/)) and charting them. **They are not
rendered by Looker.** The SQL is a plain-SQL re-implementation of the LookML logic, not the SQL
Looker generates. The dataset is synthetic and regenerated daily, so figures drift between runs.

![Headline KPIs](docs/images/kpis_real.png)

**Revenue trend and mix**

![Monthly revenue](docs/images/revenue_trend_real.png)

- Full months roughly doubled, from $236K in January to $491K in November. The two light bars are
  partial months and are not comparable.
- The monthly figures add up to $4,372,176 against $4,372,202 in the KPI tile. The $26 gap comes
  from the two queries running a few minutes apart on a sliding 365-day window.

![Top categories](docs/images/top_categories_real.png)

- Outerwear & Coats and Jeans together make up about 24% of revenue ($1.04M of $4.37M).

![Top brands](docs/images/top_brands_real.png)

**Customers**

![RFM segments](docs/images/rfm_segments_real.png)

- Champions are 19.5% of customers and 34.5% of revenue.
- At Risk (R <= 2, F >= 3) is the second-largest revenue segment, 29.9%, with 21.4% of customers.
  This is the natural target for a win-back campaign.
- Promising / New is 13.6% of customers but only 3.8% of revenue, so it is mostly early-life buyers.

![Cohort retention](docs/images/cohort_retention_real.png)

- Month-1 retention is 3.3% to 5.6% for the 2025 cohorts. Across the 2026 cohorts it rises from
  about 5.4% (March) to 13.7% (November). Because this is synthetic data, that step-up may reflect
  how the dataset is generated, not a real behavioural change.

![Web funnel](docs/images/web_funnel_real.png)

- 26.7% of sessions end in a purchase. 63.4% of sessions add to cart, and 42.1% of carts convert,
  so 57.9% of carts are abandoned.
- Every session contains a product view, so that funnel step is 100%. That is a property of the
  dataset, not a modelling choice.

---

## 3. Architecture

```
manifest.lkml                           constants (connection, dataset)
thelook_advanced.model.lkml             datagroups, access grants, value formats, includes
views/base/        7 views              users, orders, order_items, products,
                                        inventory_items, distribution_centers, events
views/derived/     4 derived tables     user_order_facts, customer_rfm,
                                        cohort_retention, sessions
refinements/       3 layers             cross-view margin/distance, dynamic Liquid fields, PII masking
explores/          9 explores           sales (abstract base, hidden source, main, regional),
                                        customers, cohort_retention, sessions, events, inventory
tests/             7 data tests
dashboards/        2 dashboards         executive_overview, customer_insights
docs/              images + SQL         layout schematics and plain-SQL equivalents of the tiles
```

Dependency chain of persisted tables:

```
order_items_facts_source (hidden explore)
   -> user_order_facts (native derived table, rebuilt on daily_etl)
        -> customer_rfm (SQL PDT, daily_etl)
events      -> sessions         (SQL PDT, hourly_events, partitioned and clustered)
order_items -> cohort_retention (SQL PDT, daily_etl)
order_items explore -> 2 aggregate tables (daily_etl)
```

---

## 4. Design decisions

- **Hidden source explore for the native derived table.** `user_order_facts` is joined into the
  main `order_items` explore, so building it from that same explore would be circular. A hidden
  `order_items_facts_source` explore (which does not join the NDT) breaks the loop, and the
  data tests reuse it so the public explore's `always_filter` does not interfere.
- **Refinements instead of one giant view.** `order_items` holds fields that stand alone. Fields
  that need other views (margin needs `inventory_items`, distance needs `users` and
  `distribution_centers`) or Liquid (dynamic metrics) live in `refinements/`, so the base view
  stays small and valid in any explore.
- **Masking, not hiding, for PII.** `required_access_grants` removes a field entirely, which can
  break dashboards. Names and emails are instead masked in SQL from the `pii_access` user
  attribute, and a `customer_label` dimension gives everyone a safe identifier.
- **Retention as ratio of sums.** `retention_rate` divides summed active customers by summed
  cohort size, so it stays correct whether you group by cohort, by month offset, or overall,
  instead of averaging percentages.
- **Cost control.** Datagroups trigger PDT rebuilds only when new data lands, aggregate tables
  serve the two most common query shapes, and the main explores carry a default date filter.
- **Constants for portability.** Connection name and source dataset are manifest constants, so
  pointing the model at a private copy of the data is a one-line change.

---

## 5. Feature map

| Technique | File |
|---|---|
| Constants in `connection`, `sql_table_name`, `sql_trigger` | `manifest.lkml`, all views |
| Datagroups (`sql_trigger`, `max_cache_age`) tied to PDTs and explores | model file |
| Access grants (`required_access_grants`) | model, `products`, `inventory_items`, margin refinement |
| Custom named value formats | model file |
| Abstract explore with `extension: required`, `extends`, `view_name` | `explores/sales.explore.lkml` |
| Breaking NDT circular dependencies with a hidden explore | `sales.explore.lkml` + `user_order_facts` |
| Native derived table with `derived_column` window functions | `user_order_facts` |
| SQL PDT stacked on another PDT via `${view.SQL_TABLE_NAME}` | `customer_rfm` |
| BigQuery `partition_keys` and `cluster_keys` on PDTs | `sessions`, `user_order_facts` |
| Aggregate awareness (`aggregate_table`) | `order_items` explore |
| Row-level security (`access_filter`) | `order_items_regional` explore |
| `always_filter` | `order_items`, `events` explores |
| Refinements (`view: +name`) | `refinements/` |
| Liquid: `parameter`, `_parameter_value`, `label_from_parameter`, `html` | `order_items_dynamic` |
| Liquid: `{% date_start %}` / `{% date_end %}` period-over-period | `order_items_dynamic` |
| Liquid: user attributes inside SQL for masking | `users_privacy` |
| `dimension_group` of type `time` and `duration` | `order_items`, `inventory_items`, `users` |
| `tier`, `bin`, `case`, `yesno`, `location`, `distance`, `zipcode` dimensions | various |
| Measure types: `count_distinct`, `median`, `percent_of_total`, `running_total`, filtered measures | `order_items` |
| Role-playing join with `from` | `sessions` explore (`buyer_facts`) |
| Links and drill to a LookML dashboard | `users.country`, `products.brand` |
| Data tests | `tests/data_quality.lkml` |
| LookML dashboards with parameter filters and conditional formatting | `dashboards/` |

---

## 6. Setup

1. **Connection**: in Looker, Admin > Database > Connections, create a BigQuery connection named
   `bigquery_thelook` (or change `CONNECTION_NAME` in `manifest.lkml`). The service account needs
   `BigQuery Job User` on your billing project and read access to the public dataset.
2. **PDT scratch dataset**: enable *Persistent Derived Tables* on the connection and set a temp
   dataset. It must be in the `US` location, the same as the public dataset, otherwise PDT builds
   fail with a location mismatch.
3. **Project**: Develop > Manage LookML Projects > New LookML Project > *Blank Project*, connect a
   Git repo, then add these files keeping the folder structure.
4. **User attributes** (Admin > User Attributes, all strings, with defaults):

   | Name | Default | Used by |
   |---|---|---|
   | `department` | `sales` | `can_see_cost` grant (allowed: finance, executive, admin) |
   | `pii_access` | `no` | `can_see_pii` grant and email/name masking |
   | `allowed_country` | *(unset)* | `access_filter` on `order_items_regional` |

5. **Validate**: *Validate LookML*, then *Project Health > Run Data Tests*.
6. **Build PDTs**: run a query from any explore in Development Mode, then deploy to production.

---

## 7. Reproducing the dashboard numbers without Looker

[`docs/sql/dashboard_tile_queries.sql`](docs/sql/dashboard_tile_queries.sql) contains plain
BigQuery SQL for the main tiles (KPIs, trend, mix, top brands, RFM, cohort retention, web funnel).
They run in the free BigQuery Sandbox (no billing account needed) against the public dataset.
Results for 01, 02 and 04 to 08 are saved in [`docs/data/`](docs/data/) and charted in section 2.

To repeat: open BigQuery Studio, run one block at a time, export the result as CSV, replace the
matching file in `docs/data/` and re-render the charts.

Limits of this approach:
- The SQL approximates the LookML logic. It is **not the SQL Looker would generate**, and it does
  not exercise Looker-specific behaviour (access grants, Liquid, aggregate awareness, PDT builds).
- Query 03 (revenue by traffic source) has not been run yet, so that tile has no chart.
- Figures drift between runs because the dataset is regenerated daily.

---

## 8. Known limitations and next steps

**Limitations**
- Not yet validated in Looker (see the status note at the top).
- Dashboard images are schematics and the data charts come from SQL, so there are no Looker
  screenshots.
- Aggregate tables are only used when a query's fields are a subset of the aggregate's and no
  incompatible filters apply.
- RFM scores use `NTILE` with tie-breakers, so customers with identical values are split by the
  tie-breaker columns.
- The `Revenue by US State` map and the cohort heatmap's conditional formatting are the tiles most
  likely to need tweaks on first load.

**Next steps**
- [ ] Validate in a Looker instance and replace the schematics with real screenshots.
- [ ] Run query 03 (traffic source) and add its chart.
- [ ] Add a market-basket derived table (items bought together) and an explore.
- [ ] Add referential-integrity tests (every order item has a product and a user).
- [ ] Chain PDT rebuilds so `customer_rfm` waits for `user_order_facts`.
- [ ] Add a dev/prod switch for `sql_table_name` using Liquid.
