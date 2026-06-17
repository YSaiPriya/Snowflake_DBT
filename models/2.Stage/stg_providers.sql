
SELECT DISTINCT
    Provider_ID AS provider_id,
    Provider_Type AS provider_type
FROM {{ source('healthcare', 'CLAIMS_RAW') }}