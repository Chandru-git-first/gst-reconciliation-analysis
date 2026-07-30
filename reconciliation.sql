-- GST Reconciliation — SQL Logic
-- All table/column names and figures below are illustrative.

-- ============================================================
-- Step 0: Pre-processing (data quality fixes applied before joining)
-- ============================================================

-- Normalize vendor names (same carrier, inconsistent spelling/casing)
-- Applied via CASE/lookup to the Vendor column in all 3 tables:
--   'indigo', 'indigo airlines', 'INDIGO'      -> 'IndiGo'
--   'vistara', 'VISTARA', 'vistara airlines'    -> 'Vistara'
--   'air india', 'AIR INDIA', 'air-india'       -> 'Air India'
--   'spicejet', 'SPICEJET'                      -> 'SpiceJet'

-- Remove exact full-row duplicates before joining
DELETE FROM gst_invoice WHERE ctid NOT IN (
    SELECT MIN(ctid) FROM gst_invoice
    GROUP BY supplier_gstin, invoice_number, invoice_date,
             tax_rate, invoice_total_gst, invoice_total_amount, ticket_pnr
); -- removes exact duplicate rows

DELETE FROM gst_booking WHERE ctid NOT IN (
    SELECT MIN(ctid) FROM gst_booking
    GROUP BY ticket_pnr, transaction_type, vendor, transaction_amount, transaction_date
); -- removes exact duplicate rows

-- ============================================================
-- Step 1: Base join — 2A/2B (all rows) LEFT JOIN Invoice
-- ============================================================

SELECT
    a.*,
    CASE WHEN i.invoice_number IS NOT NULL
         THEN 'Invoice received' ELSE 'Not received' END AS invoice_status,
    a.total_gst - i.invoice_total_gst AS gst_difference,
    i.invoice_number, i.invoice_total_gst,
    i.ticket_pnr AS inv_ticket_pnr, i.vendor AS inv_vendor
INTO reconciled_step1
FROM gst_2a2b a
LEFT JOIN gst_invoice i
    ON a.invoice_note_number = i.invoice_number
   AND a.supplier_gstin      = i.supplier_gstin
   AND a.tax_rate            = i.tax_rate
   AND a.transaction_type    = i.transaction_type;

-- ============================================================
-- Step 2: Add booking status
-- ============================================================

SELECT
    r.*,
    CASE
        WHEN r.invoice_number IS NULL THEN 'No invoice to check'
        WHEN bk.ticket_pnr IS NOT NULL THEN 'Booking matched'
        ELSE 'Booking not matched'
    END AS booking_status
INTO reconciled_final
FROM reconciled_step1 r
LEFT JOIN gst_booking bk
    ON r.inv_ticket_pnr   = bk.ticket_pnr
   AND r.transaction_type = bk.transaction_type
   AND r.inv_vendor       = bk.vendor;  -- normalized vendor names used here

-- ============================================================
-- Step 3: Vendors with highest pending GST
-- ============================================================

SELECT
    vendor,
    SUM(total_gst)      AS pending_gst,
    COUNT(*)            AS unmatched_invoice_count,
    SUM(total_amount)   AS unmatched_txn_value
FROM reconciled_final
WHERE invoice_status = 'Not received'
  AND transaction_type = 'Invoice'
GROUP BY vendor
ORDER BY pending_gst DESC;
