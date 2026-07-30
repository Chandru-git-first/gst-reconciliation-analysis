# GST Reconciliation — From Raw Government Data to Client-Ready Deliverable

**Project 3 of my data analyst portfolio.** A simulated GST reconciliation exercise: matching travel-invoice records against GSTR-2A/2B (the government's system showing GST officially declared by vendors) to determine how much Input Tax Credit is confirmed versus still pending — then translating that technical output into deliverables a non-technical client and an external vendor can both act on.

*All data in this repo is invented for illustration. No real company, vendor, or transaction data is used.*

## Why this project

My first two portfolio projects (EDA + statistical validation, and SQL/Power BI dashboarding) cover the analytical side of the job. This one covers the business-analyst side: taking a technical reconciliation result and turning it into a client summary and a vendor escalation — the communication layer that usually decides whether an analysis actually gets acted on.

## The workflow

**1. Data quality pass** — raw data from multiple systems never joins cleanly. Found and fixed: vendor names spelled 3-4 different ways per carrier, exact duplicate rows, same-invoice-reference-different-amount conflicts, and GST header totals that didn't match their own component sum. See `data_quality_log.md`.

**2. Reconciliation join** — a two-stage SQL join: 2A/2B against Invoice records (to flag confirmed vs. pending GST), then against a Booking log (to catch invoices with no real booking behind them). See `reconciliation.sql`.

**3. Findings** — pending GST exposure wasn't evenly spread: one vendor accounted for roughly 9 out of every 10 rupees at stake, telling the client exactly where to focus first. See `sample_reconciled_output.csv` for the (invented) row-level output.

**4. Client translation** — a plain-language one-pager that skips the SQL entirely and leads with the number, who it's with, and what happens next. See `client_onepager.md`.

**5. Closing the loop** — a structured vendor escalation email: the gap, the top few invoices driving most of it, a clear ask, and a deadline. See `vendor_escalation_email.md`.

## What this reinforced

Reconciliation work isn't about the join itself — it's catching the several ways real data quietly lies to you before trusting a number enough to put it in front of a client, then converting a technical finding into something two different audiences (an internal stakeholder and an external vendor) can each act on without needing to understand the SQL behind it.

## Files in this repo

| File | What it is |
|---|---|
| `reconciliation.sql` | Data cleaning + join logic + aggregation query |
| `data_quality_log.md` | Every data issue found, with counts and examples |
| `sample_reconciled_output.csv` | Invented row-level reconciled output |
| `client_onepager.md` | Plain-language summary for a non-technical stakeholder |
| `vendor_escalation_email.md` | Escalation email template for the vendor with the largest gap |

## Tools used

PostgreSQL (SQL logic), Excel/CSV for the reconciled output, plain-language writing for the client and vendor-facing deliverables.
