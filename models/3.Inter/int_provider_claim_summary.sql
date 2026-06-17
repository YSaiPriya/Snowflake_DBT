SELECT
    provider_id,
    provider_type,
    COUNT(*) AS total_claims,
    SUM(billed_amount) AS total_billed_amount,
    SUM(approved_amount) AS total_approved_amount,
    AVG(approval_ratio) AS avg_approval_ratio,
    SUM(fraud_label) AS fraud_claims
FROM {{ ref('stg_claims') }}
GROUP BY
    provider_id,
    provider_type