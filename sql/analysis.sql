-- SYNTHETIC TRAINING EXAMPLE: NOT A REAL PHARMACY CONTRACT CALCULATION.
-- Simplified expected payment = ingredient_basis * multiplier + dispensing_fee.
-- Only PAID claims; valid contract date; one payment per claim.
-- A positive potential_underpayment is a review flag, not confirmed recoverable revenue.

WITH claim_comparison AS (
 SELECT cl.claim_id, p.payer_name, cl.service_date, cl.drug_code, cl.pharmacy_id,
        cl.ingredient_basis, pay.paid_amount,
        ROUND(cl.ingredient_basis * ct.ingredient_multiplier + ct.dispensing_fee, 2) AS expected_amount,
        ROUND((cl.ingredient_basis * ct.ingredient_multiplier + ct.dispensing_fee) - pay.paid_amount, 2) AS variance_amount
 FROM claims AS cl
 JOIN payers AS p ON p.payer_id = cl.payer_id
 JOIN contracts AS ct ON ct.payer_id = cl.payer_id
    AND cl.service_date BETWEEN ct.effective_from AND ct.effective_to
 JOIN payments AS pay ON pay.claim_id = cl.claim_id
 WHERE cl.claim_status = 'PAID'
)
SELECT payer_name,
       COUNT(*) AS paid_claims,
       ROUND(SUM(expected_amount),2) AS expected_total,
       ROUND(SUM(paid_amount),2) AS paid_total,
       COUNT(CASE WHEN variance_amount > 0.05 THEN 1 END) AS flagged_claims,
       ROUND(SUM(CASE WHEN variance_amount > 0.05 THEN variance_amount ELSE 0 END),2) AS potential_underpayment
FROM claim_comparison
GROUP BY payer_name
ORDER BY potential_underpayment DESC;

-- DETAIL: inspect the largest positive discrepancies before asserting underpayment.
WITH claim_comparison AS (
 SELECT cl.claim_id,p.payer_name,cl.service_date,cl.drug_code,cl.pharmacy_id,
        ROUND(cl.ingredient_basis * ct.ingredient_multiplier + ct.dispensing_fee,2) AS expected_amount,
        pay.paid_amount,
        ROUND((cl.ingredient_basis * ct.ingredient_multiplier + ct.dispensing_fee) - pay.paid_amount,2) AS variance_amount
 FROM claims cl
 JOIN payers p ON p.payer_id=cl.payer_id
 JOIN contracts ct ON ct.payer_id=cl.payer_id AND cl.service_date BETWEEN ct.effective_from AND ct.effective_to
 JOIN payments pay ON pay.claim_id=cl.claim_id
 WHERE cl.claim_status='PAID'
)
SELECT * FROM claim_comparison WHERE variance_amount > 0.05 ORDER BY variance_amount DESC LIMIT 25;

-- DATA QUALITY: Paid claims missing payment records or applicable contract.
SELECT cl.claim_id, cl.payer_id, cl.service_date,
       CASE WHEN pay.claim_id IS NULL THEN 'MISSING_PAYMENT'
            WHEN ct.contract_id IS NULL THEN 'MISSING_CONTRACT' END AS exception_type
FROM claims cl
LEFT JOIN payments pay ON pay.claim_id=cl.claim_id
LEFT JOIN contracts ct ON ct.payer_id=cl.payer_id AND cl.service_date BETWEEN ct.effective_from AND ct.effective_to
WHERE cl.claim_status='PAID' AND (pay.claim_id IS NULL OR ct.contract_id IS NULL);
