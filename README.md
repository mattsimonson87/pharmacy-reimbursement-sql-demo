# Pharmacy Revenue Integrity | Reimbursement Analytics

![R](https://img.shields.io/badge/R-276DC3?style=flat&logo=r&logoColor=white)
![Shiny](https://img.shields.io/badge/Shiny-Interactive_Analytics-2196F3)
![SQLite](https://img.shields.io/badge/SQLite-003B57?style=flat&logo=sqlite&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-Relational_Analytics-4479A1)
![Data](https://img.shields.io/badge/Data-Synthetic-orange)

## Overview

Pharmacy Revenue Integrity is an interactive analytics application for monitoring third-party payer reimbursement, identifying potential contractual payment discrepancies, and supporting claim-level financial investigations.

The application integrates pharmacy claims, payer contracts, and payment records within a relational SQLite database. SQL provides the foundation for contract matching, reimbursement calculations, and data validation, while R and Shiny deliver interactive analytics and executive reporting.

**This is an independent analytics project built using entirely synthetic data. It is not affiliated with any employer or pharmacy organization.**

## Business Objectives

- Monitor expected versus actual reimbursement across third-party payers.
- Quantify potential financial exposure associated with payment discrepancies.
- Identify and prioritize claims requiring further investigation.
- Provide traceability from executive-level metrics to individual claims and applicable contract terms.
- Establish data quality and financial reconciliation controls.

## Application Features

### Executive Overview

Provides an integrated view of reimbursement performance, with interactive filters for payer, pharmacy, and service date.

- Financial and operational KPIs, including reimbursement rate, discrepancy frequency, and payment turnaround.
- Monthly reimbursement trends and payer-level financial comparisons.
- Dynamic, rule-based executive insights that respond to filter selections.
- Detailed payer performance summary with conditional formatting.

### Claim Investigation

Supports investigation of individual reimbursement discrepancies through an interactive claim review workspace.

- Searchable and filterable claim records with variance classifications.
- Selectable claims with detailed expected-versus-actual payment reconciliation.
- Applicable contract terms, effective dates, and reimbursement calculation components.
- Claim information, payment dates, and recommended review actions.
- CSV export of application-filtered claim records.

### Methodology & Data Quality

Documents the analytical framework and validation controls supporting the application.

- Database population statistics and relational data model.
- Reimbursement formulas and variance classification rules.
- Nine database integrity and financial reconciliation checks.
- Business assumptions, analytical limitations, and future development opportunities.

## Illustrative Analytical Results

The synthetic dataset contains 600 claims across three fictional payers, five pharmacies, and 40 unique drug codes, with service dates from August through November 2026.

| Metric | Result |
|---|---:|
| Total claims | 600 |
| Paid claims analyzed | 542 |
| Denied claims | 30 |
| Reversed claims | 28 |
| Expected reimbursement | $83,050.56 |
| Actual reimbursement | $82,301.87 |
| Net reimbursement variance | $748.69 |
| Potential underpayments | $748.55 |
| Claims flagged for review | 79 |
| Discrepancy flag rate | 14.58% |
| Reimbursement rate | 99.10% |
| Average days from service to payment | 10.67 |
| Validation checks passed | 9 of 9 |

These figures illustrate the analytical workflow and do not represent actual pharmacy performance or confirmed recoverable revenue.

## Technical Architecture

```mermaid
flowchart TD
    A[SQLite Relational Database] --> B[SQL Calculation and Validation Layer]
    B --> C[R Data Access and Analytics]
    C --> D[Shiny Application]
    D --> E[Executive Overview]
    D --> F[Claim Investigation]
    D --> G[Methodology and Data Quality]
```

| Technology | Purpose |
|---|---|
| SQLite | Relational data storage |
| SQL | Joins, CTEs, effective-date matching, reimbursement calculations, and validation |
| DBI / RSQLite | Read-only database connectivity |
| R / dplyr | Reusable analytical functions, aggregation, and KPI calculations |
| Shiny / bslib | Interactive application and responsive interface |
| Plotly / DT | Interactive charts, claim investigation, and tabular reporting |
| CSS / SVG | Interface styling and relational schema visualization |
| Git / GitHub | Version control and documentation |

## Relational Data Model

![Relational Data Model](www/data_model.svg)

| Table | Purpose |
|---|---|
| `payers` | Third-party payer entities |
| `contracts` | Reimbursement terms and contract effective dates |
| `claims` | Pharmacy claim transactions |
| `payments` | Recorded reimbursement amounts and payment dates |

Claims are matched to contracts using payer identifiers and service dates. Payments are joined at the claim level. The analytical dataset contains one record per eligible claim in the current synthetic database.

## Reimbursement Methodology

Expected reimbursement is calculated using the applicable simplified payer contract:

```text
Expected Reimbursement = (Ingredient Basis × Contract Multiplier) + Dispensing Fee

Reimbursement Variance = Expected Reimbursement − Actual Payment
```

Expected reimbursement is rounded to cents before calculating the variance.

| Classification | Rule |
|---|---|
| Potential Underpayment | Variance > $0.05 |
| Within Tolerance | Absolute variance ≤ $0.05 |
| Potential Overpayment | Variance < -$0.05 |

Only paid claims with an applicable contract and recorded payment are included in the reimbursement variance analysis. Denied and reversed claims are excluded.

Potential underpayments are aggregated separately from net variance so that positive and negative discrepancies do not obscure potential underpayment exposure. The discrepancy flag rate is the proportion of analyzed claims with an absolute variance exceeding the tolerance. The reimbursement rate is total actual reimbursement divided by total expected reimbursement.

## Data Quality & Financial Reconciliation

The application implements nine validation controls across the source database and analytical dataset.

| Validation Check | Exceptions | Result |
|---|---:|---|
| Paid claims without payments | 0 | Pass |
| Paid claims without applicable contracts | 0 | Pass |
| Paid claims with overlapping contracts | 0 | Pass |
| Payments preceding service dates | 0 | Pass |
| Payments associated with non-paid claims | 0 | Pass |
| Contracts with invalid effective dates | 0 | Pass |
| Duplicate analytical claims | 0 | Pass |
| Paid claim count difference | 0 | Pass |
| Financial reconciliation exceptions | 0 | Pass |

Financial reconciliation verifies that aggregate expected reimbursement less aggregate actual reimbursement equals the sum of calculated claim-level variances.

All nine checks pass against the current dataset. These controls establish consistency within the defined analytical model; they are not a comprehensive production audit framework.

## Repository Structure

```text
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
└── README.md
```

## Running the Application

### 1. Clone the repository

```bash
git clone https://github.com/mattsimonson87/pharmacy-reimbursement-sql-demo.git
cd pharmacy-reimbursement-sql-demo
```

### 2. Install R dependencies

```r
install.packages(c(
  "shiny", "bslib", "bsicons", "DBI", "RSQLite",
  "dplyr", "plotly", "DT", "scales", "lubridate"
))
```

### 3. Launch

From the project root in R or RStudio:

```r
shiny::runApp()
```

The bundled SQLite database is accessed through read-only connections. No external database server or API credentials are required.

### Standalone SQL Analysis

The original SQL analysis is retained and can be executed independently using the SQLite command-line interface:

```bash
sqlite3 -header -column data/demo.sqlite < sql/analysis.sql
```

## Scope & Limitations

The reimbursement model uses simplified contractual terms and assumes one recorded payment per paid claim. It does not model actual payer reimbursement methodologies, remittance adjustments, claim reversals and rebills, member cost sharing, complex contract amendments, or 340B arrangements.

The five-cent variance tolerance and payer summary color thresholds are illustrative analytical settings, not contractual requirements or industry benchmarks. Flagged discrepancies require investigation and do not constitute confirmed payment errors or recoverable revenue.

## Production Implementation Considerations

Transitioning the application into a production analytics solution would require validated business requirements, authoritative data sources, and collaboration with pharmacy reimbursement subject matter experts.

| Area | Potential Extension |
|---|---|
| Contract Management | Validated reimbursement provisions, historical amendments, and effective-date controls |
| Payment Reconciliation | Remittance-level matching, adjustments, reversals, and rebilling |
| Contractual Rate Validation | GER, BER, and PLC analysis using validated contractual definitions |
| 340B Analytics | Account-level financial performance, budget versus actual, and opportunity review |
| Pricing Analytics | Usual and customary pricing, retail pricing, and discount card performance |
| Exception Management | Investigation assignments, review status, resolution documentation, and escalation |

## Author

**Matthew Simonson**  
M.S. Applied Economics, University of Minnesota

[GitHub Profile](https://github.com/mattsimonson87)

## Project Status

Functional proof of concept for pharmacy reimbursement analytics, contractual payment validation, and interactive financial reporting.
