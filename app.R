# --------------------------------------------------
# Pharmacy Revenue Integrity
# Application initialization
# --------------------------------------------------

# Packages

library(shiny)
library(bslib)
library(bsicons)
library(dplyr)
library(plotly)
library(DT)
library(scales)
library(lubridate)

# Reusable functions

source("R/database.R", local = TRUE)
source("R/analytics.R", local = TRUE)
source("R/components.R", local = TRUE)

# Initialize analytical datasets

reimbursement <- get_reimbursement_data()

database_summary <- get_database_summary()

quality_results <- bind_rows(
  get_data_quality(),
  validate_reimbursement(
    reimbursement,
    database_summary
  )
)

# Application components

source("app/ui.R", local = TRUE)
source("app/server.R", local = TRUE)

# Launch application

shinyApp(ui = ui, server = server)