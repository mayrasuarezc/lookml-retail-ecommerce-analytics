view: customer_ltv {
  derived_table: {
    datagroup_trigger: retail_daily_refresh
    sql:
      SELECT
        user_id,
        MIN(created_at) AS first_order_at,
        MAX(created_at) AS last_order_at,
        COUNT(DISTINCT order_id) AS lifetime_orders,
        SUM(CASE WHEN status NOT IN ('Cancelled', 'Returned') THEN sale_price ELSE 0 END) AS lifetime_net_revenue
      FROM `bigquery-public-data.thelook_ecommerce.order_items`
      GROUP BY 1
    ;;
  }

  dimension: user_id {
    primary_key: yes
    type: number
    sql: ${TABLE}.user_id ;;
  }

  dimension_group: first_order {
    type: time
    timeframes: [date, month, year]
    sql: ${TABLE}.first_order_at ;;
  }

  dimension: lifetime_orders {
    type: number
    sql: ${TABLE}.lifetime_orders ;;
  }

  dimension: is_repeat_customer {
    type: yesno
    sql: ${lifetime_orders} > 1 ;;
  }

  measure: average_ltv {
    label: "Average Customer LTV"
    type: average
    value_format_name: eur_0
    sql: ${TABLE}.lifetime_net_revenue ;;
  }

  measure: repeat_purchase_rate {
    label: "Repeat Purchase Rate (%)"
    type: number
    value_format_name: percent_1
    sql: COUNTIF(${is_repeat_customer}) / NULLIF(COUNT(${user_id}), 0) ;;
  }
}