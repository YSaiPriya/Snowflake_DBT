{{
    config(
        materialized='incremental',
        incremental_strategy='merge',
        unique_key='ID'
    )
}}

SELECT
    ID,
    MEMBERID,
    MEMBERIDSHORT,
    EMPLOYER_ID,
    CLIENTID,
    FAMILY_ID,
    PLAN_ID,
    MEMBERRELATIONSHIPCODE_ID,
    CARDID,
    ALTMEMBERID,
    ALTGROUPID,
    NETWORKPREFIX,
    FIRST_NAME,
    LAST_NAME,
    EMAIL_ADDRESS,
    PHONE_NUMBER,
    ISACTIVE,
    CURRENT_DATE() AS LAST_UPDATED,
    DATE_INACTIVE
FROM {{ ref('stg_member_source') }}