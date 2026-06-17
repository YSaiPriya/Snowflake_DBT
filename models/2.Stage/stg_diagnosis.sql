SELECT DISTINCT
    Diagnosis_Code AS diagnosis_code
FROM {{ source('healthcare', 'CLAIMS_RAW') }}