WITH claim_comparison AS (
    SELECT
        cl.claim_id,
        cl.payer_id,
        p.payer_name,
        cl.pharmacy_id,
        cl.drug_code,
        cl.service_date,
        pay.payment_date,
        cl.quantity,
        cl.claim_status,
        cl.ingredient_basis,
        ct.contract_id,
        ct.effective_from,
        ct.effective_to,
        ct.ingredient_multiplier,
        ct.dispensing_fee,
        pay.paid_amount,
        ROUND(
            cl.ingredient_basis * ct.ingredient_multiplier
            + ct.dispensing_fee, 2
        ) AS expected_amount

    FROM claims AS cl

    INNER JOIN payers AS p
        ON cl.payer_id = p.payer_id

    INNER JOIN contracts AS ct
        ON cl.payer_id = ct.payer_id
        AND cl.service_date BETWEEN
            ct.effective_from AND ct.effective_to

    INNER JOIN payments AS pay
        ON cl.claim_id = pay.claim_id

    WHERE cl.claim_status = 'PAID'
),

claim_variance AS (
    SELECT
        *,
        ROUND(expected_amount - paid_amount, 2)
            AS variance_amount

    FROM claim_comparison
)

SELECT
    *,
    ROUND(
        100.0 * variance_amount
        / NULLIF(expected_amount, 0), 2
    ) AS variance_pct,

    CASE
        WHEN variance_amount > 0.05
            THEN 'Potential Underpayment'
        WHEN variance_amount < -0.05
            THEN 'Potential Overpayment'
        ELSE 'Within Tolerance'
    END AS variance_status,

    CAST(
        julianday(payment_date) - julianday(service_date)
        AS INTEGER
    ) AS days_to_payment

FROM claim_variance

ORDER BY claim_id;
