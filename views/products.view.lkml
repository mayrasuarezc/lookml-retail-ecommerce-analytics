view: products {
  sql_table_name: `bigquery-public-data.thelook_ecommerce.products` ;;

  dimension: id {
    primary_key: yes
    type: number
    sql: ${TABLE}.id ;;
  }

  dimension: name {
    type: string
    sql: ${TABLE}.name ;;
  }

  dimension: brand {
    type: string
    sql: ${TABLE}.brand ;;
  }

  dimension: category {
    type: string
    sql: ${TABLE}.category ;;
  }

  dimension: department {
    type: string
    sql: ${TABLE}.department ;;
  }

  dimension: retail_price {
    type: number
    value_format_name: eur
    sql: ${TABLE}.retail_price ;;
  }

  dimension: cost {
    type: number
    value_format_name: eur
    sql: ${TABLE}.cost ;;
  }

  measure: total_cost {
    label: "Total COGS"
    type: sum
    value_format_name: eur_0
    sql: ${cost} ;;
  }
}