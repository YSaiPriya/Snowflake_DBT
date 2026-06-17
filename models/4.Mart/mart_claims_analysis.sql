SELECT
    c.claim_id,
    c.member_age,
    c.gender,
    c.state,
    c.diagnosis_code,
    c.provider_id,
    p.provider_type,
    c.length_of_stay,
    c.billed_amount,
    c.approved_amount,
    c.member_responsibility,
    c.approval_ratio,
    c.claim_date,
    c.fraud_label,

    CASE
        WHEN c.fraud_label = 1 THEN 'Fraud'
        ELSE 'Not Fraud'
    END AS fraud_status,

    CASE
        WHEN c.billed_amount >= 8000 THEN 'Very High'
        WHEN c.billed_amount >= 5000 THEN 'High'
        WHEN c.billed_amount >= 3000 THEN 'Medium'
        ELSE 'Low'
    END AS claim_amount_category

FROM {{ ref('stg_claims') }} c
LEFT JOIN {{ ref('stg_providers') }} p
    ON c.provider_id = p.provider_id