select
    claim_id as claim_id,
    member_age as member_age,
    gender as gender,
    state as state,
    diagnosis_code as diagnosis_code,
    provider_id as provider_id,
    provider_type as provider_type,
    length_of_stay as length_of_stay,
    billed_amount as billed_amount,
    approved_amount as approved_amount,
    claim_date as claim_date,
    fraud_label as fraud_label,
    member_responsibility as member_responsibility,
    approval_ratio as approval_ratio
from {{ source("healthcare", "CLAIMS_RAW") }}
