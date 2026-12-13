
# Pharmacy Revenue Integrity | Reimbursement Analytics

![R](https://img.shields.io/badge/R-276DC3?style=flat&logo=r&logoColor=white)
![Shiny](https://img.shields.io/badge/Shiny-Interactive_Analytics-2196F3)
![SQLite](https://img.shields.io/badge/SQLite-003B57?style=flat&logo=sqlite&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-Relational_Analytics-4479A1)
![Data](https://img.shields.io/badge/Data-Synthetic-orange)

An interactive analytics application demonstrating how pharmacy claims, payer contracts, and recorded payments can be integrated to identify potential reimbursement discrepancies, monitor payer performance, and support claim-level financial investigations.

**Independent portfolio project. All data are synthetic and illustrative. This application is not affiliated with or developed for any employer.**

## Project Overview

This project explores how SQL, relational databases, R, and Shiny can be applied to pharmacy revenue cycle analytics and contractual reimbursement validation.

The application was developed around three primary business objectives:

- Monitor reimbursement performance across third-party payers.
- Identify and investigate potential contractual payment discrepancies.
- Establish transparent data quality and financial reconciliation controls.

The project demonstrates the complete analytical workflow, from relational data modeling and SQL-based calculations to interactive executive reporting and claim-level investigation.

## Application Features

### Executive Overview

An interactive dashboard designed to support reimbursement monitoring and executive-level reporting.

- Expected and actual reimbursement
- Potential underpayment exposure
- Reimbursement realization rate
- Claim discrepancy frequency
- Average payment turnaround
- Monthly reimbursement trends
- Payer-level financial comparisons
- Dynamic, rule-based executive insights
- Detailed payer performance summary with conditional formatting
- Interactive payer, pharmacy, and service date filters

### Claim Investigation

An analytical workspace for reviewing individual reimbursement discrepancies.

- Searchable and filterable claim-level records
- Potential underpayment and overpayment classifications
- Interactive claim selection
- Contract-level reimbursement calculations
- Expected versus actual payment reconciliation
- Applicable contract terms and effective dates
- Claim and payment transaction details
- Recommended investigation steps
- CSV export of application-filtered claim records

### Methodology & Data Quality

A transparent overview of the analytical framework, source data, and validation controls.

- Database population statistics
- Relational data model visualization
- Reimbursement calculation methodology
- Nine database and financial validation checks
- Business assumptions and analytical limitations
- Potential future business applications

## Illustrative Analytical Results

The synthetic database contains 600 claims across three fictional payers, five pharmacies, and 40 unique drug codes.

| Metric | Result |
|---|---:|
| Total claims | 600 |
| Paid claims included in analysis | 542 |
| Denied claims | 30 |
| Reversed claims | 28 |
| Expected reimbursement | $83,050.56 |
| Actual reimbursement | $82,301.87 |
| Net reimbursement variance | $748.69 |
| Potential underpayments | $748.55 |
| Claims flagged for review | 79 |
| Discrepancy flag rate | 14.58% |
| Reimbursement realization rate | 99.10% |
| Average payment turnaround | 10.67 days |
| Data quality checks passed | 9 of 9 |

These results are generated exclusively from fabricated data and do not represent actual payer behavior, pharmacy performance, or recoverable revenue.

## Technical Architecture

The application separates data storage, SQL-based business logic, reusable R functions, and interactive reporting.

```mermaid
flowchart TD
    A[SQLite Relational Database] --> B[SQL Analytical and Validation Layer]
    B --> C[R Data Access and Business Analytics]
    C --> D[Shiny Application]
    D --> E[Executive Overview]
    D --> F[Claim Investigation]
    D --> G[Methodology and Data Quality]
```

### Technologies

| Technology | Application |
|---|---|
| SQLite | Relational data storage |
| SQL | Joins, CTEs, contract matching, variance calculations, and validation |
| DBI / RSQLite | Database connectivity |
| R / dplyr | Analytical transformations and KPI calculations |
| Shiny / bslib | Interactive application development |
| Plotly | Interactive data visualization |
| DT | Searchable tables and conditional formatting |
| CSS / SVG | Application styling and relational schema visualization |
| Git / GitHub | Version control and project documentation |

## Relational Data Model

![Relational Data Model](www/data_model.svg)

The database consists of four relational tables:

- **Payers:** Fictional third-party payer entities.
- **Contracts:** Simplified reimbursement terms and effective dates.
- **Claims:** Synthetic pharmacy claim transactions.
- **Payments:** Recorded reimbursement amounts and payment dates.

Claims are matched to applicable contracts using payer identifiers and service dates. Recorded payments are joined at the claim level.

## Reimbursement Methodology

Expected reimbursement is calculated using a deliberately simplified contractual formula:

```
Expected Reimbursement =
    (Ingredient Basis × Contract Multiplier)
    + Dispensing Fee

Reimbursement Variance =
    Expected Reimbursement − Actual Payment
```

Expected reimbursement is rounded to cents before calculating the variance.

| Variance Classification | Condition |
|---|---|
| Potential Underpayment | Variance greater than $0.05 |
| Within Tolerance | Absolute variance of $0.05 or less |
| Potential Overpayment | Variance less than -$0.05 |

Only paid claims with an applicable contract and recorded payment are included in reimbursement variance calculations.

Potential underpayments are calculated separately from net reimbursement variance to avoid obscuring potential financial exposure through offsetting payment differences.

## Data Quality and Financial Reconciliation

The application implements nine validation checks:

| Validation Check | Result |
|---|---|
| Paid claims without payments | Pass |
| Paid claims without applicable contracts | Pass |
| Paid claims with overlapping contracts | Pass |
| Payments preceding service dates | Pass |
| Payments associated with non-paid claims | Pass |
| Contracts with invalid effective dates | Pass |
| Duplicate analytical claims | Pass |
| Paid claim count difference | Pass |
| Financial reconciliation exceptions | Pass |

All nine checks pass against the current synthetic dataset.

These controls help establish analytical consistency and identify exceptions requiring investigation. They are not intended to constitute a comprehensive production audit framework.

## Project Structure

```
pharmacy-reimbursement-sql-demo/
├── app.R
├── app/
│   ├── ui.R
│   └── server.R
├── R/
│   ├── _disable_autoload.R
│   ├── analytics.R
│   ├── components.R
│   └── database.R
├── data/
│   └── demo.sqlite
├── sql/
│   ├── analysis.sql
│   ├── claim_reimbursement.sql
│   ├── data_quality.sql
│   └── schema.sql
├── scripts/
│   └── explore.R
├── outputs/
│   └── example_output.csv
├── www/
│   ├── styles.css
│   └── data_model.svg
├── docs/
│   └── screenshots/
├── .gitignore
├── pharmacy-reimbursement-sql-demo.Rproj
└── README.md
```

## Run Locally

### 1. Clone the repository

```bash
git clone https://github.com/mattsimonson87/pharmacy-reimbursement-sql-demo.git

cd pharmacy-reimbursement-sql-demo
```

### 2. Install required R packages

```r
install.packages(c(
  "shiny",
  "bslib",
  "bsicons",
  "DBI",
  "RSQLite",
  "dplyr",
  "plotly",
  "DT",
  "scales",
  "lubridate"
))
```

### 3. Launch the application

Open the RStudio project or set your working directory to the project root.

```r
shiny::runApp()
```

The application uses a bundled SQLite database through read-only connections. No external database server, API credentials, or confidential data are required.

### Reproduce the Original SQL Analysis

Using the SQLite command-line interface from the project root:

```bash
sqlite3 -header -column data/demo.sqlite < sql/analysis.sql
```

The original SQL analysis and example output are retained to demonstrate the progression from standalone SQL queries to an integrated analytical application.

## Business Assumptions and Limitations

This project intentionally simplifies pharmacy reimbursement to demonstrate analytical methodology rather than replicate actual contractual reimbursement arrangements.

The current model does not incorporate:

- Actual payer reimbursement methodologies
- Remittance-level adjustments
- Claim reversals and rebilling workflows
- Multiple payment adjustments
- Member cost sharing
- Complex contractual provisions
- Contract amendments
- 340B arrangements

Flagged discrepancies represent potential payment differences requiring further investigation, not confirmed contractual violations or recoverable revenue.

Real-world implementation would require authoritative data sources, validated business requirements, and collaboration with pharmacy reimbursement subject matter experts.

## Potential Future Enhancements

- **Contract Management:** Historical amendments and complex reimbursement provisions.
- **Payment Reconciliation:** Remittance-level adjustments and transaction matching.
- **340B Analytics:** Budget versus actual performance and opportunity identification.
- **Contractual Rate Validation:** GER, BER, and PLC analysis based on validated contractual definitions.
- **Pricing Analytics:** Usual and customary pricing, retail pricing, and discount card performance.
- **Exception Management:** Investigation assignments, review status, documented resolutions, and escalation workflows.

## Author

**Matthew Simonson**

Applied analytics professional with experience in R, Python, SQL, interactive application development, predictive modeling, forecasting, and process improvement.

M.S. Applied Economics, University of Minnesota.

[GitHub Profile](https://github.com/mattsimonson87)

## Project Status

Functional portfolio proof of concept developed to demonstrate the application of data analytics, relational database design, financial reconciliation, and interactive reporting to pharmacy revenue integrity.

No real patient, pharmacy, payer, financial, or confidential employer data are included.
