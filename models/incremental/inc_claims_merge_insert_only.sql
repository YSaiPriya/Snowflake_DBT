{{
    config(
        materialized='incremental',
        unique_key='claim_id',
        incremental_strategy='merge',
        merge_exclude_columns=[
            'member_age',
            'gender',
            'state',
            'diagnosis_code',
            'provider_id',
            'provider_type',
            'length_of_stay',
            'billed_amount',
            'approved_amount',
            'claim_date',
            'fraud_label',
            'member_responsibility',
            'approval_ratio',
            'dbt_inserted_at'
        ]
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
    current_timestamp() AS dbt_inserted_at
FROM {{ ref('stg_claims') }}

{% if is_incremental() %}
WHERE claim_id NOT IN (
    SELECT claim_id
    FROM {{ this }}
)
{% endif %}