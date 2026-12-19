# LookML Retail E-commerce Analytics

Semantic layer and BI-as-Code portfolio project modeling Retail E-commerce KPIs against Google BigQuery's public `thelook_ecommerce` schema. Built to demonstrate LookML architecture, Data Engineering collaboration, and executive reporting readiness for international retail analytics roles.

> **Environment Note:** Google does not provide a permanent free personal Looker developer sandbox. The `.lkml` models, views, PDTs, and dashboard definitions in this repository are authored offline as BI-as-Code and paired with a visual reporting plan for stakeholder enablement.

## Repository Structure

```text
├── manifest.lkml
├── models/retail_ecommerce.model.lkml
├── views/
│   ├── order_items.view.lkml
│   ├── orders.view.lkml
│   ├── users.view.lkml
│   └── products.view.lkml
├── pdt_views/customer_ltv.view.lkml
├── dashboards/executive_retail_overview.dashboard.lookml
└── assets/