{{
    config(
        materialized='incremental',
        incremental_strategy='append'
    )
}}

SELECT
    claim_id,
    provider_id,
    diagnosis_code,
    state,
    billed_amount,
    approved_amount,
    fraud_label,
    claim_date,
    current_timestamp() AS dbt_loaded_at
FROM {{ ref('stg_claims') }}

{% if is_incremental() %}
WHERE claim_date > (
    SELECT COALESCE(MAX(claim_date), '1900-01-01'::DATE)
    FROM {{ this }}
)
{% endif %}