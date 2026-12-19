- dashboard: executive_retail_overview
  title: "Executive Retail E-commerce Overview"
  layout: newspaper

  filters:
  - name: date_range
    title: "Order Date"
    type: field_filter
    default_value: "90 days"
    model: retail_ecommerce
    explore: order_items
    field: order_items.created_date
  - name: country
    title: "Country"
    type: field_filter
    model: retail_ecommerce
    explore: order_items
    field: users.country
  - name: category
    title: "Category"
    type: field_filter
    model: retail_ecommerce
    explore: order_items
    field: products.category

  elements:
  - title: "Net Revenue"
    name: net_revenue_kpi
    model: retail_ecommerce
    explore: order_items
    type: single_value
    fields: [order_items.net_revenue]
    row: 0
    col: 0
    width: 6
    height: 4

  - title: "AOV"
    name: aov_kpi
    model: retail_ecommerce
    explore: order_items
    type: single_value
    fields: [order_items.average_order_value]
    row: 0
    col: 6
    width: 6
    height: 4

  - title: "Return Rate (%)"
    name: return_rate_kpi
    model: retail_ecommerce
    explore: order_items
    type: single_value
    fields: [order_items.return_rate]
    row: 0
    col: 12
    width: 6
    height: 4

  - title: "Repeat Purchase Rate (%)"
    name: rpr_kpi
    model: retail_ecommerce
    explore: order_items
    type: single_value
    fields: [customer_ltv.repeat_purchase_rate]
    row: 0
    col: 18
    width: 6
    height: 4

  - title: "Net Revenue Trend by Month"
    name: revenue_trend
    model: retail_ecommerce
    explore: order_items
    type: looker_line
    fields: [order_items.created_month, order_items.net_revenue]
    row: 4
    col: 0
    width: 16
    height: 8

  - title: "Units Sold by Category"
    name: category_breakdown
    model: retail_ecommerce
    explore: order_items
    type: looker_bar
    fields: [products.category, order_items.count_items]
    row: 4
    col: 16
    width: 8
    height: 8