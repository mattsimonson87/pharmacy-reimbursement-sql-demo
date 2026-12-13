
# --------------------------------------------------
# Claim reimbursement detail component
# --------------------------------------------------

claim_detail_card <- function(claim) {
  
  detail_row <- function(label, value) {
    
    div(
      class = "d-flex justify-content-between py-2 border-bottom",
      span(class = "text-muted", label),
      strong(value)
    )
  }
  
  variance_color <- if (
    abs(claim$variance_amount) > 0.05
  ) {
    "text-danger"
  } else {
    "text-success"
  }
  
  card(
    
    card_header(
      paste("Claim", claim$claim_id, "- Reimbursement Investigation")
    ),
    
    layout_columns(
      
      col_widths = c(4, 4, 4),
      
      value_box(
        title = "Expected Payment",
        value = dollar(claim$expected_amount),
        showcase = bs_icon("calculator"),
        theme = "primary"
      ),
      
      value_box(
        title = "Actual Payment",
        value = dollar(claim$paid_amount),
        showcase = bs_icon("cash-stack"),
        theme = "primary"
      ),
      
      value_box(
        title = "Reimbursement Variance",
        value = dollar(claim$variance_amount),
        showcase = bs_icon("clipboard-check"),
        theme = if (
          abs(claim$variance_amount) > 0.05
        ) "warning" else "success"
      )
    ),
    
    layout_columns(
      
      col_widths = c(6, 6),
      
      card(
        
        card_header("Contract Reconciliation"),
        
        detail_row(
          "Contract ID",
          claim$contract_id
        ),
        
        detail_row(
          "Contract Effective From",
          claim$effective_from
        ),
        
        detail_row(
          "Contract Effective To",
          claim$effective_to
        ),
        
        detail_row(
          "Ingredient Basis",
          dollar(claim$ingredient_basis)
        ),
        
        detail_row(
          "Contract Multiplier",
          percent(
            claim$ingredient_multiplier,
            accuracy = 0.1
          )
        ),
        
        detail_row(
          "Adjusted Ingredient Basis",
          dollar(
            claim$ingredient_basis *
              claim$ingredient_multiplier
          )
        ),
        
        detail_row(
          "Dispensing Fee",
          dollar(claim$dispensing_fee)
        ),
        
        detail_row(
          "Expected Reimbursement",
          dollar(claim$expected_amount)
        ),
        
        detail_row(
          "Actual Reimbursement",
          dollar(claim$paid_amount)
        ),
        
        div(
          class = paste(
            "d-flex justify-content-between pt-3",
            variance_color
          ),
          
          strong("Reimbursement Variance"),
          
          strong(dollar(claim$variance_amount))
        )
      ),
      
      card(
        
        card_header("Claim Information"),
        
        detail_row("Payer", claim$payer_name),
        
        detail_row("Pharmacy", claim$pharmacy_id),
        
        detail_row("Drug Code", claim$drug_code),
        
        detail_row("Quantity", claim$quantity),
        
        detail_row(
          "Service Date",
          as.character(claim$service_date)
        ),
        
        detail_row(
          "Payment Date",
          as.character(claim$payment_date)
        ),
        
        detail_row(
          "Days to Payment",
          claim$days_to_payment
        ),
        
        detail_row(
          "Variance Percentage",
          paste0(claim$variance_pct, "%")
        ),
        
        detail_row(
          "Classification",
          claim$variance_status
        )
      )
    ),
    
    card(
      
      card_header("Recommended Review Actions"),
      
      if (abs(claim$variance_amount) > 0.05) {
        
        tags$ol(
          
          tags$li(
            "Verify the applicable payer contract and
             effective dates."
          ),
          
          tags$li(
            "Validate the reimbursement calculation
             against contractual terms."
          ),
          
          tags$li(
            "Reconcile the recorded payment against
             remittance documentation."
          ),
          
          tags$li(
            "Determine whether further payer investigation
             or follow-up is warranted."
          )
        )
        
      } else {
        
        p(
          "The recorded reimbursement is within the
           defined five-cent tolerance. No discrepancy
           is flagged by the current analytical rules."
        )
      },
      
      tags$small(
        class = "text-muted",
        "This is a synthetic analytical demonstration.
         Flagged differences are not confirmed payment errors."
      )
    )
  )
}


executive_insights_card <- function(insights) {
  
  insight_row <- function(title, description, icon_name) {
    
    div(
      class = "insight-row",
      
      div(
        class = "insight-icon",
        bs_icon(icon_name, size = "1.5rem")
      ),
      
      div(
        class = "insight-content",
        tags$strong(title),
        tags$p(description)
      )
    )
  }
  
  card(
    class = "executive-insights",
    fill = FALSE,
    
    card_header(
      bs_icon("lightbulb"),
      "Executive Insights"
    ),
    
    layout_columns(
      col_widths = c(6, 6, 6, 6),
      fill = FALSE,
      
      insight_row(
        "Reimbursement Performance",
        insights$performance,
        "graph-up"
      ),
      
      insight_row(
        "Potential Financial Exposure",
        insights$exposure,
        "exclamation-triangle"
      ),
      
      insight_row(
        "Payer Prioritization",
        insights$prioritization,
        "bullseye"
      ),
      
      insight_row(
        "Payment Turnaround",
        insights$turnaround,
        "clock"
      )
    ),
    
    tags$small(
      class = "text-muted",
      "Insights reflect the current filter selection.
       All data are synthetic."
    )
  )
}

database_summary_cards <- function(summary) {
  
  summary_box <- function(title, value, icon_name) {
    
    value_box(
      title = title,
      value = scales::comma(value),
      showcase = bs_icon(icon_name)
    )
  }
  
  layout_columns(
    col_widths = c(2, 2, 2, 2, 2, 2),
    fill = FALSE,
    
    summary_box(
      "Total Claims",
      summary$total_claims,
      "database"
    ),
    
    summary_box(
      "Paid Claims",
      summary$paid_claims,
      "check-circle"
    ),
    
    summary_box(
      "Excluded Claims",
      summary$denied_claims +
        summary$reversed_claims,
      "dash-circle"
    ),
    
    summary_box(
      "Payers",
      summary$payers,
      "building"
    ),
    
    summary_box(
      "Pharmacies",
      summary$pharmacies,
      "geo-alt"
    ),
    
    summary_box(
      "Unique Drugs",
      summary$unique_drugs,
      "capsule"
    )
  )
}
