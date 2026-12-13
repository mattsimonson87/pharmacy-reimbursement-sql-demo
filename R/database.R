get_reimbursement_data <- function(
    db_path = "data/demo.sqlite",
    sql_path = "sql/claim_reimbursement.sql"
) {
  
  con <- DBI::dbConnect(
    RSQLite::SQLite(),
    dbname = db_path,
    flags = RSQLite::SQLITE_RO
  )
  
  on.exit(DBI::dbDisconnect(con), add = TRUE)
  
  query <- paste(
    readLines(sql_path),
    collapse = "\n"
  )
  
  data <- DBI::dbGetQuery(con, query)
  
  data <- data |>
    dplyr::mutate(
      service_date = as.Date(service_date),
      payment_date = as.Date(payment_date)
    )
  
  return(data)
}

get_data_quality <- function(
    db_path = "data/demo.sqlite",
    sql_path = "sql/data_quality.sql"
) {
  
  con <- DBI::dbConnect(
    RSQLite::SQLite(),
    dbname = db_path,
    flags = RSQLite::SQLITE_RO
  )
  
  on.exit(DBI::dbDisconnect(con), add = TRUE)
  
  query <- paste(
    readLines(sql_path),
    collapse = "\n"
  )
  
  DBI::dbGetQuery(con, query)
}

get_database_summary <- function(
    db_path = "data/demo.sqlite"
) {
  
  con <- DBI::dbConnect(
    RSQLite::SQLite(),
    dbname = db_path,
    flags = RSQLite::SQLITE_RO
  )
  
  on.exit(DBI::dbDisconnect(con), add = TRUE)
  
  DBI::dbGetQuery(
    con,
    "
    SELECT
      COUNT(*) AS total_claims,

      SUM(
        CASE WHEN claim_status = 'PAID'
        THEN 1 ELSE 0 END
      ) AS paid_claims,

      SUM(
        CASE WHEN claim_status = 'DENIED'
        THEN 1 ELSE 0 END
      ) AS denied_claims,

      SUM(
        CASE WHEN claim_status = 'REVERSED'
        THEN 1 ELSE 0 END
      ) AS reversed_claims,

      COUNT(DISTINCT payer_id) AS payers,

      COUNT(DISTINCT pharmacy_id) AS pharmacies,

      COUNT(DISTINCT drug_code) AS unique_drugs,

      MIN(service_date) AS first_service_date,

      MAX(service_date) AS last_service_date

    FROM claims
    "
  )
}