library(DBI)
library(RSQLite)
library(dplyr)

con <- dbConnect(
  SQLite(),
  dbname = "data/demo.sqlite",
  flags = SQLITE_RO
)

claims <- dbReadTable(con, "claims")
contracts <- dbReadTable(con, "contracts")
payers <- dbReadTable(con, "payers")
payments <- dbReadTable(con, "payments")

dbDisconnect(con)

# Claim status distribution
claims %>%
  count(claim_status)

# Date coverage
range(claims$service_date)
range(payments$payment_date)

# Number of pharmacies and drugs
n_distinct(claims$pharmacy_id)
n_distinct(claims$drug_code)

# Payer contracts
contracts %>%
  left_join(payers, by = "payer_id")

# Preview claims and payments
head(claims)
head(payments)

con <- dbConnect(
  SQLite(),
  dbname = "data/demo.sqlite",
  flags = SQLITE_RO
)

reimbursement <- dbGetQuery(
  con,
  paste(
    readLines("sql/claim_reimbursement.sql"),
    collapse = "\n"
  )
)

dbDisconnect(con)

reimbursement <- reimbursement %>%
  mutate(
    service_date = as.Date(service_date),
    payment_date = as.Date(payment_date)
  )


# Validate claim coverage and uniqueness
reimbursement %>%
  summarise(
    rows = n(),
    unique_claims = n_distinct(claim_id),
    duplicate_claims = n() - n_distinct(claim_id)
  )

# Reimbursement variance distribution
reimbursement %>%
  group_by(variance_status) %>%
  summarise(
    claims = n(),
    expected = sum(expected_amount),
    actual = sum(paid_amount),
    variance = sum(variance_amount),
    .groups = "drop"
  )

# Payer-level summary
reimbursement %>%
  group_by(payer_name) %>%
  summarise(
    claims = n(),
    expected = sum(expected_amount),
    actual = sum(paid_amount),
    net_variance = sum(variance_amount),
    potential_underpayment = sum(
      variance_amount[variance_amount > 0.05]
    ),
    flagged_claims = sum(variance_amount > 0.05),
    avg_days_to_payment = mean(days_to_payment),
    .groups = "drop"
  )
