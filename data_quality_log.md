# Data Quality Log

Reviewed across all 3 source tables before running the reconciliation join. All figures below are invented for illustration.

## 1. Vendor name inconsistencies
Same carrier appearing under multiple spellings/casing across tables — e.g. "IndiGo", "INDIGO", "Indigo Airlines"; "Vistara", "VISTARA"; "Air India", "AIR INDIA", "Air-India". Normalized to one canonical name per carrier before joining and aggregating — otherwise the same vendor splits into 3-4 separate rows in every summary.

## 2. GST math errors
16 invoice rows where Total GST didn't equal the sum of CGST + SGST + IGST — a header/component mismatch that would silently distort totals if not caught and corrected before aggregation.

## 3. Missing keys
A handful of rows in each table with blank GSTIN or Ticket/PNR — these can't be matched on the join key and fall into "not received" by default rather than being forced into a false match.

## 4. Duplicate entries
412 exact full-row duplicates in the Invoice table and 63 in the Booking table, removed before joining to avoid double-counting GST.

9 cases of the same Invoice Number + Ticket/PNR appearing twice with two different amounts — a true "same reference, different value" conflict, not a duplicate. First occurrence retained, both flagged for manual confirmation rather than silently averaged or summed.

## 5. Secondary flag — invoice matched but booking not matched
A set of invoices that matched a 2A/2B entry but have no corresponding Booking record for the same Ticket/PNR + Vendor. Not a GST gap, but a booking-data trust gap worth a separate follow-up.

## Net effect
Without deduplication and the header/component check, both matched and unmatched GST figures would have been overstated. All figures in the reconciled output and client deliverables are post-cleanup.
