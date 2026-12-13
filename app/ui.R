# --------------------------------------------------
# User interface
# --------------------------------------------------

ui <- page_navbar(
  
  title = "Pharmacy Revenue Integrity",
  
  header = tags$head(
    tags$link(
      rel = "stylesheet",
      type = "text/css",
      href = "styles.css"
    )
  ),
  
  theme = bs_theme(
    version = 5,
    bootswatch = "flatly",
    primary = "#234766",
    secondary = "#64748b"
  ),
  
  fillable = FALSE,
  
  sidebar = sidebar(
    
    title = "Analysis Filters",
    width = 260,
    
    selectInput(
      "payer",
      "Payer",
      choices = c(
        "All Payers",
        sort(unique(reimbursement$payer_name))
      )
    ),
    
    selectInput(
      "pharmacy",
      "Pharmacy",
      choices = c(
        "All Pharmacies",
        sort(unique(reimbursement$pharmacy_id))
      )
    ),
    
    dateRangeInput(
      "dates",
      "Service Date",
      start = min(reimbursement$service_date),
      end = max(reimbursement$service_date),
      min = min(reimbursement$service_date),
      max = max(reimbursement$service_date)
    ),
    
    actionButton(
      "reset_filters",
      "Reset Filters",
      icon = icon("rotate-left"),
      width = "100%"
    ),
    
    hr(),
    
    strong("About this application"),
    
    p(
      "A synthetic portfolio demonstration of pharmacy
       reimbursement analytics and contractual payment
       validation."
    ),
    
    tags$small(
      "All claims, payers, contracts and payment records
       are fictional."
    )
  ),
  
  # ------------------------------------------------
  # Executive Overview
  # ------------------------------------------------
  
  nav_panel(
    
    "Executive Overview",
    
    h3("Reimbursement Performance"),
    
    p(
      class = "text-muted",
      "Monitor contractual reimbursement performance
       and identify potential payment discrepancies."
    ),
    
    layout_columns(
      
      col_widths = c(4, 4, 4),
      
      value_box(
        title = "Expected Reimbursement",
        value = textOutput("expected"),
        showcase = bs_icon("calculator"),
        theme = "primary"
      ),
      
      value_box(
        title = "Actual Reimbursement",
        value = textOutput("actual"),
        showcase = bs_icon("cash-stack"),
        theme = "primary"
      ),
      
      value_box(
        title = "Potential Underpayments",
        value = textOutput("underpayment"),
        showcase = bs_icon("exclamation-triangle"),
        theme = "warning"
      )
    ),
    
    layout_columns(
      
      col_widths = c(4, 4, 4),
      
      value_box(
        title = "Reimbursement Rate",
        value = textOutput("reimbursement_rate"),
        showcase = bs_icon("percent")
      ),
      
      value_box(
        title = "Claims Flagged for Review",
        value = textOutput("flagged"),
        showcase = bs_icon("clipboard-check")
      ),
      
      value_box(
        title = "Average Days to Payment",
        value = textOutput("payment_days"),
        showcase = bs_icon("calendar-check")
      )
    ),
    
    uiOutput("executive_insights"),
    
    layout_columns(
      
      col_widths = c(7, 5),
      
      card(
        card_header("Monthly Reimbursement Trends"),
        full_screen = TRUE,
        plotlyOutput("monthly_trend", height = "330px")
      ),
      
      card(
        card_header("Potential Underpayments by Payer"),
        full_screen = TRUE,
        plotlyOutput("payer_variance", height = "330px")
      )
    ),
    
    accordion(
      open = FALSE,
      
      accordion_panel(
        "Detailed Payer Performance Summary",
        DTOutput("payer_summary"),
        icon = bs_icon("table")
      )
    )
  ),
  
  # ------------------------------------------------
  # Claim Investigation
  # ------------------------------------------------
  
  nav_panel(
    
    "Claim Investigation",
    
    h3("Claim-Level Reimbursement Review"),
    
    p(
      class = "text-muted",
      "Investigate payment differences and trace
       expected reimbursement to applicable contract terms."
    ),
    
    card(
      class = "filter-card",
      fill = FALSE,
      
      card_header("Claim Review Filters"),
      
      layout_columns(
        col_widths = c(8, 4),
        fill = FALSE,
        
        selectInput(
          "variance_status",
          "Variance Classification",
          choices = c(
            "All Claims",
            "Potential Underpayment",
            "Potential Overpayment",
            "Within Tolerance"
          ),
          selected = "Potential Underpayment",
          width = "100%"
        ),
        
        div(
          style = "padding-top: 30px;",
          downloadButton(
            "download_claims",
            "Export Claims"
          )
        )
      )
    ),
    
    card(
      card_header("Claim Reimbursement Detail"),
      
      full_screen = TRUE,
      fill = FALSE,
      
      p(
        class = "text-muted",
        bs_icon("hand-index-thumb"),
        " Click any claim row to view its detailed
    reimbursement reconciliation below."
      ),
      
      DTOutput("claim_table")
    ),
    
    uiOutput("claim_detail")
  ),
  
  # ------------------------------------------------
  # Methodology
  # ------------------------------------------------
  
  
  nav_panel(
    
    "Methodology & Data Quality",
    
    h3("Analytical Methodology & Data Quality"),
    
    p(
      class = "text-muted",
      "Review the analytical framework, source data,
     validation controls and business assumptions
     supporting reimbursement analysis."
    ),
    
    h5("Database Overview"),
    
    database_summary_cards(database_summary),
    
    p(
      class = "text-muted",
      
      paste0(
        "Service date coverage: ",
        database_summary$first_service_date,
        " through ",
        database_summary$last_service_date,
        ". Database statistics are independent of
       dashboard filters."
      )
    ),
    
    layout_columns(
      
      col_widths = c(5, 7),
      
      card(
        fill = FALSE,
        
        card_header(
          bs_icon("calculator"),
          "Reimbursement Methodology"
        ),
        
        p(
          "Expected reimbursement is calculated
         using the fictional contract applicable
         to each claim's payer and service date."
        ),
        
        h6("Expected Reimbursement"),
        
        tags$pre(
          "Ingredient Basis x Multiplier\n+ Dispensing Fee"
        ),
        
        h6("Reimbursement Variance"),
        
        tags$pre(
          "Expected - Actual"
        ),
        
        h6("Variance Classification"),
        
        div(
          class = "methodology-rule text-danger",
          strong("Potential Underpayment"),
          p("Variance greater than $0.05")
        ),
        
        div(
          class = "methodology-rule text-success",
          strong("Within Tolerance"),
          p("Absolute variance of $0.05 or less")
        ),
        
        div(
          class = "methodology-rule text-primary",
          strong("Potential Overpayment"),
          p("Variance less than -$0.05")
        ),
        
        tags$small(
          class = "text-muted",
          "Expected reimbursement is rounded to cents
         before calculating the payment variance."
        )
      ),
      
      card(
        fill = FALSE,
        
        card_header(
          bs_icon("diagram-3"),
          "Relational Data Model"
        ),
        
        tags$img(
          src = "data_model.svg",
          alt = "Pharmacy reimbursement relational data model",
          style = "width: 100%; height: auto;"
        ),
        
        p(
          class = "text-muted",
          "Claims are matched to applicable contracts
         using payer identifiers and effective dates.
         Recorded payments are then joined at the
         claim level."
        )
      )
    ),
    
    card(
      fill = FALSE,
      
      card_header(
        bs_icon("shield-check"),
        "Database Integrity & Financial Reconciliation"
      ),
      
      uiOutput("validation_summary"),
      
      DTOutput("quality_checks"),
      
      tags$small(
        class = "text-muted",
        "Validation checks apply to the complete
       synthetic database, independently of
       dashboard filters."
      )
    ),
    
    layout_columns(
      
      col_widths = c(6, 6),
      
      card(
        fill = FALSE,
        
        card_header(
          bs_icon("info-circle"),
          "Business Assumptions & Limitations"
        ),
        
        tags$ul(
          
          tags$li(
            "All claims, contracts, payers and payment
           records are fictional."
          ),
          
          tags$li(
            "Variance analysis includes only paid claims
           with recorded payments and applicable contracts."
          ),
          
          tags$li(
            "Denied and reversed claims are excluded
           from reimbursement calculations."
          ),
          
          tags$li(
            "Flagged discrepancies require investigation
           and are not confirmed recoverable revenue."
          ),
          
          tags$li(
            "Contract calculations are simplified and
           do not represent actual payer agreements."
          ),
          
          tags$li(
            "Remittance adjustments, member cost sharing,
           complex reimbursement terms and 340B
           arrangements are not modeled."
          )
        )
      ),
      
      card(
        fill = FALSE,
        
        card_header(
          bs_icon("graph-up-arrow"),
          "Potential Future Enhancements"
        ),
        
        tags$ul(
          
          tags$li(
            strong("Contract Management: "),
            "Historical contract amendments and
           more complex reimbursement provisions."
          ),
          
          tags$li(
            strong("Payment Reconciliation: "),
            "Remittance-level adjustments, reversals
           and rebilled transactions."
          ),
          
          tags$li(
            strong("340B Analytics: "),
            "Account-level financial performance,
           budget versus actual and opportunity review."
          ),
          
          tags$li(
            strong("Contractual Rate Validation: "),
            "GER, BER and PLC analysis based on
           validated contractual definitions."
          ),
          
          tags$li(
            strong("Pricing Analytics: "),
            "U&C, retail pricing and discount
           card performance."
          ),
          
          tags$li(
            strong("Exception Management: "),
            "Review assignments, investigation status
           and documented resolution."
          )
        ),
        
        tags$small(
          class = "text-muted",
          "Future functionality would require validated
         business requirements and authoritative
         data sources."
        )
      )
    ),
    
    card(
      fill = FALSE,
      
      card_header("Project Transparency"),
      
      p(
        "This independent portfolio project demonstrates
       SQL-based reimbursement analysis, financial
       validation and interactive reporting using
       R and Shiny."
      ),
      
      tags$a(
        bs_icon("github"),
        " View GitHub Source Code",
        href = paste0(
          "https://github.com/mattsimonson87/",
          "pharmacy-reimbursement-sql-demo"
        ),
        target = "_blank"
      )
    )
  )
)
