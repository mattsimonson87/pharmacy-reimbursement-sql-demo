WITH contract_matches AS (
    SELECT
        cl.claim_id,
        COUNT(ct.contract_id) AS matches
    FROM claims cl
    LEFT JOIN contracts ct
        ON cl.payer_id = ct.payer_id
        AND cl.service_date BETWEEN
            ct.effective_from AND ct.effective_to
    WHERE cl.claim_status = 'PAID'
    GROUP BY cl.claim_id
)

SELECT
    'Paid claims without payments' AS validation,
    COUNT(*) AS exceptions
FROM claims cl
LEFT JOIN payments pay
    ON cl.claim_id = pay.claim_id
WHERE cl.claim_status = 'PAID'
    AND pay.claim_id IS NULL

UNION ALL

SELECT
    'Paid claims without applicable contracts',
    COUNT(*)
FROM contract_matches
WHERE matches = 0

UNION ALL

SELECT
    'Paid claims with overlapping contracts',
    COUNT(*)
FROM contract_matches
WHERE matches > 1

UNION ALL

SELECT
    'Payments preceding service date',
    COUNT(*)
FROM payments pay
JOIN claims cl
    ON pay.claim_id = cl.claim_id
WHERE pay.payment_date < cl.service_date

UNION ALL

SELECT
    'Payments associated with non-paid claims',
    COUNT(*)
FROM payments pay
JOIN claims cl
    ON pay.claim_id = cl.claim_id
WHERE cl.claim_status <> 'PAID'

UNION ALL

SELECT
    'Contracts with invalid effective dates',
    COUNT(*)
FROM contracts
WHERE effective_from > effective_to;
