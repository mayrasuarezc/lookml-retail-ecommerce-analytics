connection: "@{connection_name}"

include: "/views/*.view.lkml"
include: "/pdt_views/*.view.lkml"

datagroup: retail_daily_refresh {
  sql_trigger: SELECT MAX(created_at) FROM `bigquery-public-data.thelook_ecommerce.order_items` ;;
  max_cache_age: "24 hours"
  description: "Refreshes caches and PDTs when new order items land in the warehouse."
}

persist_with: retail_daily_refresh

explore: order_items {
  label: "Retail E-commerce Performance"
  description: "Line-item level sales, returns, profitability, and customer LTV."

  join: orders {
    type: left_outer
    sql_on: ${order_items.order_id} = ${orders.order_id} ;;
    relationship: many_to_one
  }

  join: users {
    type: left_outer
    sql_on: ${order_items.user_id} = ${users.id} ;;
    relationship: many_to_one
  }

  join: products {
    type: left_outer
    sql_on: ${order_items.product_id} = ${products.id} ;;
    relationship: many_to_one
  }

  join: customer_ltv {
    type: left_outer
    sql_on: ${order_items.user_id} = ${customer_ltv.user_id} ;;
    relationship: many_to_one
  }
}