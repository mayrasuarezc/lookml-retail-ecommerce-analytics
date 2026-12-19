view: order_items {
  sql_table_name: `bigquery-public-data.thelook_ecommerce.order_items` ;;

  dimension: id {
    primary_key: yes
    type: number
    sql: ${TABLE}.id ;;
  }

  dimension: order_id {
    type: number
    sql: ${TABLE}.order_id ;;
  }

  dimension: user_id {
    type: number
    sql: ${TABLE}.user_id ;;
  }

  dimension: product_id {
    type: number
    sql: ${TABLE}.product_id ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
  }

  dimension_group: created {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    sql: ${TABLE}.created_at ;;
  }

  dimension: sale_price {
    type: number
    value_format_name: eur
    sql: ${TABLE}.sale_price ;;
  }

  # --- Core Retail KPIs ---

  measure: count_items {
    label: "Units Sold"
    group_label: "Sales KPIs"
    type: count
  }

  measure: count_orders {
    label: "Total Orders"
    group_label: "Sales KPIs"
    type: count_distinct
    sql: ${order_id} ;;
  }

  measure: gross_revenue {
    label: "Gross Revenue (GMV)"
    group_label: "Sales KPIs"
    type: sum
    value_format_name: eur_0
    sql: ${sale_price} ;;
  }

  measure: net_revenue {
    label: "Net Revenue"
    group_label: "Sales KPIs"
    description: "Revenue excluding cancelled and returned line items."
    type: sum
    value_format_name: eur_0
    sql: ${sale_price} ;;
    filters: [status: "-Cancelled, -Returned"]
    drill_fields: [order_id, created_date, status, sale_price]
  }

  measure: average_order_value {
    label: "AOV (Average Order Value)"
    group_label: "Sales KPIs"
    type: number
    value_format_name: eur
    sql: ${net_revenue} / NULLIF(${count_orders}, 0) ;;
  }

  measure: returned_items {
    label: "Returned Units"
    group_label: "Returns"
    type: count
    filters: [status: "Returned"]
  }

  measure: return_rate {
    label: "Return Rate (%)"
    group_label: "Returns"
    type: number
    value_format_name: percent_1
    sql: ${returned_items} / NULLIF(${count_items}, 0) ;;
  }
}