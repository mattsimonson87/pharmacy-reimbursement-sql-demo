# Pharmacy Reimbursement Variance | SQL Portfolio Demo

**Synthetic, illustrative data only. Not affiliated with or built for any employer.**

A compact relational SQL demonstration of how to investigate possible pharmacy reimbursement variances. The goal is to show analytical reasoning, joins, contract-date matching, reconciliation, exception reporting, and a clear distinction between a flagged discrepancy and a confirmed underpayment.

## Business question

Given claims, payer contracts, and recorded payments, which paid claims deserve further review because their actual payment differs from a simplified expected amount?

## What is included

- `demo.sqlite`: SQLite database containing 600 fabricated claims, three fictional payers, simplified contracts, and payments. 542 claims have `PAID` status.
- `analysis.sql`: three SQL queries: payer-level variance summary, largest claim-level flags, and missing payment/contract exceptions.
- `schema.sql`: relational table definitions for reference.
- `example_output.csv`: payer-level output produced by the first query.

## Data model

- `payers` (1) to (many) `contracts`, matched by `payer_id` and effective dates.
- `payers` (1) to (many) `claims`.
- `claims` (1) to (0 or 1) `payments` in this **simplified** example.

## Reproduce

Using SQLite CLI from the project folder:

```bash
sqlite3 -header -column demo.sqlite < analysis.sql
```

Or open `demo.sqlite` in a SQLite GUI, then run the statements in `analysis.sql` individually.

## Deliberately simplified assumptions

- Expected amount = `ingredient_basis * ingredient_multiplier + dispensing_fee`.
- Contracts are fictional and apply by payer and service date.
- Only `PAID` claims are included in the variance analysis. Reversed and denied claims are excluded.
- Differences greater than $0.05 are **review flags**, not verified underpayments or recoverable revenue.
- The data deliberately contain simulated payment differences; they are not evidence of real payer behavior.
- The third query returns zero exceptions with the current generated data. It illustrates a data-quality check rather than demonstrating actual missing records.

**Not modeled:** actual payer reimbursement methodologies, remittance line items, claim reversals/rebills, multiple payment adjustments, member cost share, taxes, effective-date amendments, 340B arrangements, or recovery workflows. These must be defined and validated with domain experts before real-world use.

## What I would ask stakeholders first

1. What constitutes expected reimbursement, and which contract provisions control it?
2. What is the correct transaction grain across claim, reversal, adjustment, and remittance?
3. Which sources are authoritative for payer contracts, claims, and actual payments?
4. How should exceptions be tracked, reviewed, documented, and escalated?
5. How should 340B and other special arrangements be segmented?

## Interview discussion

> I built this small synthetic SQLite example to show how I would structure a reimbursement variance investigation. I intentionally kept the contract formula simple because I would first need to learn and validate the actual reimbursement rules. The point is the traceable SQL workflow, not a claim that the output represents real underpayments.

## Status

Exploratory portfolio proof of concept. No real patient, pharmacy, payer, financial, or confidential employer data are included.
