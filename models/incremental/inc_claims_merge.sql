{{
    config(
        materialized='incremental',
        unique_key='claim_id',
        incremental_strategy='merge'
    )
}}

SELECT
    claim_id,
    member_age,
    gender,
    state,
    diagnosis_code,
    provider_id,
    provider_type,
    length_of_stay,
    billed_amount,
    approved_amount,
    claim_date,
    fraud_label,
    member_responsibility,
    approval_ratio,
    current_timestamp() AS dbt_updated_at
FROM {{ ref('stg_claims') }}

{% if is_incremental() %}
WHERE claim_date >= (
    SELECT COALESCE(MAX(claim_date), '1900-01-01')
    FROM {{ this }}
)
{% endif %}