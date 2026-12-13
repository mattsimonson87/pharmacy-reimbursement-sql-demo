calculate_kpis <- function(data) {
  
  data |>
    dplyr::summarise(
      paid_claims = dplyr::n(),
      
      expected_reimbursement = sum(expected_amount),
      
      actual_reimbursement = sum(paid_amount),
      
      net_variance = sum(variance_amount),
      
      potential_underpayment = sum(
        variance_amount[variance_amount > 0.05]
      ),
      
      potential_overpayment = -sum(
        variance_amount[variance_amount < -0.05]
      ),
      
      flagged_claims = sum(
        abs(variance_amount) > 0.05
      ),
      
      flag_rate = ifelse(
        paid_claims > 0,
        flagged_claims / paid_claims,
        NA_real_
      ),
      
      reimbursement_rate = ifelse(
        expected_reimbursement > 0,
        actual_reimbursement / expected_reimbursement,
        NA_real_
      ),
      
      avg_days_to_payment = mean(days_to_payment)
    )
}


generate_executive_insights <- function(data) {
  
  if (nrow(data) == 0) {
    return(NULL)
  }
  
  kpi <- calculate_kpis(data)
  
  payer_summary <- data |>
    dplyr::group_by(payer_name) |>
    dplyr::summarise(
      claims = dplyr::n(),
      
      underpayment = sum(
        variance_amount[variance_amount > 0.05]
      ),
      
      flagged = sum(variance_amount > 0.05),
      
      flag_rate = flagged / claims,
      
      .groups = "drop"
    )
  
  top_exposure <- payer_summary |>
    dplyr::arrange(
      dplyr::desc(underpayment),
      payer_name
    ) |>
    dplyr::slice_head(n = 1)
  
  top_flag_rate <- payer_summary |>
    dplyr::arrange(
      dplyr::desc(flag_rate),
      payer_name
    ) |>
    dplyr::slice_head(n = 1)
  
  underpayment_claims <- sum(
    data$variance_amount > 0.05
  )
  
  performance <- paste0(
    "Actual reimbursement represents ",
    scales::percent(
      kpi$reimbursement_rate,
      accuracy = 0.01
    ),
    " of expected reimbursement across ",
    scales::comma(kpi$paid_claims),
    " paid claims, with a net variance of ",
    scales::dollar(kpi$net_variance),
    "."
  )
  
  exposure <- paste0(
    scales::comma(underpayment_claims),
    " claims (",
    scales::percent(
      underpayment_claims / kpi$paid_claims,
      accuracy = 0.01
    ),
    ") have been flagged for potential underpayment, ",
    "totaling ",
    scales::dollar(kpi$potential_underpayment),
    " in discrepancies requiring further investigation."
  )
  
  if (kpi$potential_underpayment == 0) {
    
    prioritization <- paste(
      "No potential underpayments were identified",
      "within the current filter selection."
    )
    
  } else if (nrow(payer_summary) == 1) {
    
    prioritization <- paste0(
      top_exposure$payer_name,
      " has ",
      scales::dollar(top_exposure$underpayment),
      " in potential underpayments, with ",
      scales::percent(
        top_exposure$flag_rate,
        accuracy = 0.01
      ),
      " of paid claims flagged for review."
    )
    
  } else {
    
    exposure_share <- top_exposure$underpayment /
      kpi$potential_underpayment
    
    prioritization <- paste0(
      top_exposure$payer_name,
      " accounts for ",
      scales::percent(
        exposure_share,
        accuracy = 0.01
      ),
      " of total potential underpayments. ",
      top_flag_rate$payer_name,
      " has the highest underpayment flag rate at ",
      scales::percent(
        top_flag_rate$flag_rate,
        accuracy = 0.01
      ),
      "."
    )
  }
  
  turnaround <- paste0(
    "Average payment turnaround is ",
    round(kpi$avg_days_to_payment, 1),
    " days across the selected claims."
  )
  
  list(
    performance = performance,
    exposure = exposure,
    prioritization = prioritization,
    turnaround = turnaround
  )
}

validate_reimbursement <- function(
    data,
    database_summary
) {
  
  duplicate_claims <- nrow(data) -
    dplyr::n_distinct(data$claim_id)
  
  coverage_difference <- abs(
    database_summary$paid_claims -
      dplyr::n_distinct(data$claim_id)
  )
  
  financial_difference <- round(
    sum(data$expected_amount) -
      sum(data$paid_amount) -
      sum(data$variance_amount),
    2
  )
  
  data.frame(
    validation = c(
      "Duplicate analytical claims",
      "Paid claim count difference",
      "Financial reconciliation exceptions"
    ),
    
    exceptions = c(
      duplicate_claims,
      coverage_difference,
      as.integer(abs(financial_difference) > 0.005)
    )
  )
}
