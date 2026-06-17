SELECT
    state,
    COUNT(*) AS total_claims,
    SUM(fraud_label) AS fraud_claims,
    ROUND(SUM(fraud_label) / COUNT(*) * 100, 2) AS fraud_percentage,
    SUM(billed_amount) AS total_billed_amount,
    AVG(billed_amount) AS avg_billed_amount
FROM {{ ref('stg_claims') }}
GROUP BY state