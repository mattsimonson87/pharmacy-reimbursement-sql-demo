# --------------------------------------------------
# Server
# --------------------------------------------------

server <- function(input, output, session) {
  
  # Global filters
  
  filtered_data <- reactive({
    
    req(input$payer, input$pharmacy, input$dates)
    
    data <- reimbursement
    
    if (input$payer != "All Payers") {
      
      data <- data |>
        filter(payer_name == input$payer)
    }
    
    if (input$pharmacy != "All Pharmacies") {
      
      data <- data |>
        filter(pharmacy_id == as.integer(input$pharmacy))
    }
    
    data |>
      filter(
        service_date >= input$dates[1],
        service_date <= input$dates[2]
      )
  })
  
  observeEvent(input$reset_filters, {
    
    updateSelectInput(
      session, "payer",
      selected = "All Payers"
    )
    
    updateSelectInput(
      session, "pharmacy",
      selected = "All Pharmacies"
    )
    
    updateDateRangeInput(
      session, "dates",
      start = min(reimbursement$service_date),
      end = max(reimbursement$service_date)
    )
  })
  
  # ------------------------------------------------
  # KPI calculations
  # ------------------------------------------------
  
  kpis <- reactive({
    
    calculate_kpis(filtered_data())
  })
  
  output$expected <- renderText({
    
    dollar(kpis()$expected_reimbursement)
  })
  
  output$actual <- renderText({
    
    dollar(kpis()$actual_reimbursement)
  })
  
  output$underpayment <- renderText({
    
    dollar(kpis()$potential_underpayment)
  })
  
  output$reimbursement_rate <- renderText({
    
    rate <- kpis()$reimbursement_rate
    
    if (is.na(rate)) return("N/A")
    
    percent(rate, accuracy = 0.01)
  })
  
  output$flagged <- renderText({
    
    k <- kpis()
    
    if (k$paid_claims == 0) return("0")
    
    paste0(
      k$flagged_claims,
      " (",
      percent(k$flag_rate, accuracy = 0.1),
      ")"
    )
  })
  
  output$payment_days <- renderText({
    
    days <- kpis()$avg_days_to_payment
    
    if (is.na(days)) return("N/A")
    
    paste0(round(days, 1), " days")
  })
  
  # Executive insights
  
  output$executive_insights <- renderUI({
    
    insights <- generate_executive_insights(
      filtered_data()
    )
    
    if (is.null(insights)) {
      
      return(
        card(
          card_header("Executive Insights"),
          p("No claims match the current filter selection.")
        )
      )
    }
    
    executive_insights_card(insights)
  })
  
  # ------------------------------------------------
  # Monthly reimbursement trends
  # ------------------------------------------------
  
  output$monthly_trend <- renderPlotly({
    
    data <- filtered_data()
    
    validate(
      need(nrow(data) > 0, "No matching claims.")
    )
    
    monthly <- data |>
      mutate(
        month = floor_date(service_date, "month")
      ) |>
      group_by(month) |>
      summarise(
        expected = sum(expected_amount),
        actual = sum(paid_amount),
        .groups = "drop"
      )
    
    plot_ly(monthly, x = ~month) |>
      
      add_lines(
        y = ~expected,
        name = "Expected",
        mode = "lines+markers",
        line = list(color = "#234766", width = 3),
        hovertemplate = "$%{y:,.2f}<extra>Expected</extra>"
      ) |>
      
      add_lines(
        y = ~actual,
        name = "Actual",
        mode = "lines+markers",
        line = list(color = "#159a9c", width = 3),
        hovertemplate = "$%{y:,.2f}<extra>Actual</extra>"
      ) |>
      
      layout(
        xaxis = list(
          title = "Service Month",
          tickformat = "%b %Y",
          dtick = "M1",
          tick0 = as.character(min(monthly$month))
        ),
        yaxis = list(
          title = "Reimbursement",
          tickprefix = "$",
          separatethousands = TRUE
        ),
        legend = list(
          orientation = "h",
          x = 0,
          y = 1.12
        ),
        margin = list(t = 30, b = 50)
      ) |>
      
      config(displayModeBar = FALSE)
  })
  
  # ------------------------------------------------
  # Payer performance
  # ------------------------------------------------
  
  payer_data <- reactive({
    
    filtered_data() |>
      
      group_by(payer_name) |>
      
      summarise(
        
        claims = n(),
        
        expected = sum(expected_amount),
        
        actual = sum(paid_amount),
        
        net_variance = sum(variance_amount),
        
        underpayment = sum(
          variance_amount[variance_amount > 0.05]
        ),
        
        flagged = sum(
          abs(variance_amount) > 0.05
        ),
        
        flag_rate = flagged / claims,
        
        reimbursement_rate = actual / expected,
        
        payment_days = mean(days_to_payment),
        
        .groups = "drop"
      ) |>
      
      arrange(desc(underpayment))
  })
  
  output$payer_variance <- renderPlotly({
    
    data <- payer_data()
    
    validate(
      need(nrow(data) > 0, "No matching claims.")
    )
    
    plot_ly(
      
      data,
      
      x = ~underpayment,
      y = ~reorder(payer_name, underpayment),
      
      type = "bar",
      orientation = "h",
      
      marker = list(color = "#234766"),
      
      text = ~dollar(underpayment),
      textposition = "auto",
      
      hovertemplate = paste0(
        "%{y}<br>",
        "$%{x:,.2f}",
        "<extra></extra>"
      )
    ) |>
      
      layout(
        xaxis = list(
          title = "Potential Underpayment",
          tickprefix = "$"
        ),
        yaxis = list(title = ""),
        margin = list(l = 110, t = 20)
      ) |>
      
      config(displayModeBar = FALSE)
  })
  
  output$payer_summary <- renderDT({
    
    payer_data() |>
      
      select(
        Payer = payer_name,
        Claims = claims,
        Expected = expected,
        Actual = actual,
        `Net Variance` = net_variance,
        `Potential Underpayment` = underpayment,
        Flagged = flagged,
        `Flag Rate` = flag_rate,
        `Reimbursement Rate` = reimbursement_rate,
        `Payment Days` = payment_days
      ) |>
      
      datatable(
        rownames = FALSE,
        options = list(
          dom = "t",
          scrollX = TRUE,
          ordering = TRUE
        )
      ) |>
      
      formatCurrency(
        c(
          "Expected",
          "Actual",
          "Net Variance",
          "Potential Underpayment"
        )
      ) |>
      
      formatPercentage(
        c("Flag Rate", "Reimbursement Rate"),
        digits = 2
      ) |>
      
      formatRound("Payment Days", digits = 1) |>
      
      formatStyle(
        "Potential Underpayment",
        color = styleInterval(
          0,
          c("#334155", "#b91c1c")
        ),
        fontWeight = "bold"
      ) |>
      
      formatStyle(
        "Net Variance",
        color = styleInterval(
          c(-0.05, 0.05),
          c("#15803d", "#334155", "#b91c1c")
        )
      ) |>
      
      formatStyle(
        "Flag Rate",
        backgroundColor = styleInterval(
          c(0.13, 0.155),
          c("#e3f1e7", "#fff0d5", "#fce3df")
        ),
        color = styleInterval(
          c(0.13, 0.155),
          c("#166534", "#92400e", "#991b1b")
        )
      ) |>
      
      formatStyle(
        "Reimbursement Rate",
        backgroundColor = styleInterval(
          c(0.9905, 0.9915),
          c("#fce3df", "#fff0d5", "#e3f1e7")
        ),
        color = styleInterval(
          c(0.9905, 0.9915),
          c("#991b1b", "#92400e", "#166534")
        )
      )
  })
  
  # ------------------------------------------------
  # Claim investigation
  # ------------------------------------------------
  
  investigation_data <- reactive({
    
    data <- filtered_data()
    
    req(input$variance_status)
    
    if (input$variance_status != "All Claims") {
      
      data <- data |>
        filter(
          variance_status == input$variance_status
        )
    }
    
    data |>
      arrange(desc(abs(variance_amount)))
  })
  
  output$claim_table <- renderDT({
    
    investigation_data() |>
      
      select(
        `Claim ID` = claim_id,
        Payer = payer_name,
        Pharmacy = pharmacy_id,
        `Drug Code` = drug_code,
        `Service Date` = service_date,
        Expected = expected_amount,
        Actual = paid_amount,
        Variance = variance_amount,
        `Variance %` = variance_pct
      ) |>
      
      datatable(
        
        rownames = FALSE,
        
        selection = "single",
        
        filter = "top",
        
        class = "compact stripe hover",
        
        options = list(
          pageLength = 10,
          scrollX = TRUE,
          autoWidth = TRUE,
          order = list(list(7, "desc"))
        )
      ) |>
      
      formatCurrency(
        c("Expected", "Actual", "Variance")
      ) |>
      
      formatRound(
        "Variance %",
        digits = 2
      ) |>
      
      formatStyle(
        "Variance",
        fontWeight = "bold",
        color = styleInterval(
          c(-0.05, 0.05),
          c("#15803d", "#334155", "#b91c1c")
        )
      )
  })
  
  selected_claim <- reactive({
    
    selected <- input$claim_table_rows_selected
    
    data <- investigation_data()
    
    req(
      length(selected) == 1,
      selected <= nrow(data)
    )
    
    data[selected, , drop = FALSE]
  })
  
  output$claim_detail <- renderUI({
    
    if (length(input$claim_table_rows_selected) == 0) {
      
      return(
        card(
          class = "text-center",
          card_body(
            bs_icon("search", size = "2rem"),
            
            h5(
              class = "mt-3",
              "Select a claim to begin an investigation"
            ),
            
            p(
              class = "text-muted",
              "Claim details and contractual reimbursement
             calculations will appear here."
            )
          )
        )
      )
    }
    
    claim_detail_card(selected_claim())
  })
  
  output$download_claims <- downloadHandler(
    
    filename = function() {
      
      paste0(
        "claim_reimbursement_",
        Sys.Date(),
        ".csv"
      )
    },
    
    content = function(file) {
      
      write.csv(
        investigation_data(),
        file,
        row.names = FALSE
      )
    }
  )
  
  # ------------------------------------------------
  # Database validation
  # ------------------------------------------------
  
  output$quality_checks <- renderDT({
    
    quality_results |>
      
      mutate(
        status = if_else(
          exceptions == 0,
          "Pass",
          "Review"
        )
      ) |>
      
      rename(
        Validation = validation,
        Exceptions = exceptions,
        Status = status
      ) |>
      
      datatable(
        rownames = FALSE,
        selection = "none",
        class = "compact stripe hover",
        options = list(
          dom = "t",
          ordering = FALSE
        )
      ) |>
      
      formatStyle(
        "Status",
        color = styleEqual(
          c("Pass", "Review"),
          c("#15803d", "#b91c1c")
        ),
        backgroundColor = styleEqual(
          c("Pass", "Review"),
          c("#e3f1e7", "#fce3df")
        ),
        fontWeight = "bold"
      )
  })
  
  output$validation_summary <- renderUI({
    
    total_checks <- nrow(quality_results)
    
    passed_checks <- sum(
      quality_results$exceptions == 0
    )
    
    all_passed <- passed_checks == total_checks
    
    div(
      class = if (all_passed) {
        "validation-banner validation-pass"
      } else {
        "validation-banner validation-review"
      },
      
      bs_icon(
        if (all_passed) {
          "shield-check"
        } else {
          "exclamation-triangle"
        },
        size = "1.75rem"
      ),
      
      div(
        strong(
          paste0(
            passed_checks,
            " of ",
            total_checks,
            " validation checks passed"
          )
        ),
        
        p(
          if (all_passed) {
            "No exceptions were identified by the
           implemented database and financial
           reconciliation checks."
          } else {
            "One or more validation checks require
           further investigation."
          }
        )
      )
    )
  })
}