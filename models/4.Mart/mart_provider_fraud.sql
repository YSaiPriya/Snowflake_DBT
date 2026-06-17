SELECT
    provider_id,
    provider_type,
    total_claims,
    fraud_claims,
    ROUND(fraud_claims / total_claims * 100, 2) AS fraud_rate_percentage,
    total_billed_amount,
    total_approved_amount,
    ROUND(total_billed_amount - total_approved_amount, 2) AS denied_or_unapproved_amount,
    avg_approval_ratio
FROM {{ ref('int_provider_claim_summary') }}
WHERE total_claims > 0