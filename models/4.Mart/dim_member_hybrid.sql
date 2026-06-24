{{
    config(
        materialized='incremental',
        unique_key='MEMBER_SK',
        incremental_strategy='merge',

        post_hook=[
            "
            UPDATE {{ this }} tgt
            SET
                ISACTIVE = 0,
                DATE_INACTIVE = CURRENT_DATE(),
                LAST_UPDATED = CURRENT_DATE()
            FROM {{ ref('stg_member_source') }} src
            WHERE tgt.ID = src.ID
              AND tgt.ISACTIVE = 1
              AND (
                    NVL(tgt.MEMBERID, '') <> NVL(src.MEMBERID, '')
                 OR NVL(tgt.MEMBERIDSHORT, '') <> NVL(src.MEMBERIDSHORT, '')
                 OR NVL(tgt.EMPLOYER_ID, '') <> NVL(src.EMPLOYER_ID, '')
                 OR NVL(tgt.CLIENTID, '') <> NVL(src.CLIENTID, '')
                 OR NVL(tgt.FAMILY_ID, '') <> NVL(src.FAMILY_ID, '')
                 OR NVL(tgt.PLAN_ID, '') <> NVL(src.PLAN_ID, '')
                 OR NVL(tgt.MEMBERRELATIONSHIPCODE_ID, '') <> NVL(src.MEMBERRELATIONSHIPCODE_ID, '')
                 OR NVL(tgt.CARDID, '') <> NVL(src.CARDID, '')
                 OR NVL(tgt.ALTMEMBERID, '') <> NVL(src.ALTMEMBERID, '')
                 OR NVL(tgt.ALTGROUPID, '') <> NVL(src.ALTGROUPID, '')
                 OR NVL(tgt.NETWORKPREFIX, '') <> NVL(src.NETWORKPREFIX, '')
              )
            "
        ]
    )
}}

WITH src AS (
    SELECT *
    FROM {{ ref('stg_member_source') }}
),

active_tgt AS (

    {% if is_incremental() %}

        SELECT *
        FROM {{ this }}
        WHERE ISACTIVE = 1

    {% else %}

        SELECT
            NULL AS MEMBER_SK,
            NULL AS ID,
            NULL AS MEMBERID,
            NULL AS MEMBERIDSHORT,
            NULL AS EMPLOYER_ID,
            NULL AS CLIENTID,
            NULL AS FAMILY_ID,
            NULL AS PLAN_ID,
            NULL AS MEMBERRELATIONSHIPCODE_ID,
            NULL AS CARDID,
            NULL AS ALTMEMBERID,
            NULL AS ALTGROUPID,
            NULL AS NETWORKPREFIX,
            NULL AS FIRST_NAME,
            NULL AS LAST_NAME,
            NULL AS EMAIL_ADDRESS,
            NULL AS PHONE_NUMBER,
            NULL AS ISACTIVE,
            NULL AS LAST_UPDATED,
            NULL AS DATE_INACTIVE
        WHERE 1 = 0

    {% endif %}

),

records_to_insert AS (
    SELECT
        MEMBER_SK_SEQ.NEXTVAL AS MEMBER_SK,
        src.ID,
        src.MEMBERID,
        src.MEMBERIDSHORT,
        src.EMPLOYER_ID,
        src.CLIENTID,
        src.FAMILY_ID,
        src.PLAN_ID,
        src.MEMBERRELATIONSHIPCODE_ID,
        src.CARDID,
        src.ALTMEMBERID,
        src.ALTGROUPID,
        src.NETWORKPREFIX,
        src.FIRST_NAME,
        src.LAST_NAME,
        src.EMAIL_ADDRESS,
        src.PHONE_NUMBER,
        1 AS ISACTIVE,
        CURRENT_DATE() AS LAST_UPDATED,
        NULL AS DATE_INACTIVE
    FROM src
    LEFT JOIN active_tgt tgt
        ON src.ID = tgt.ID
    WHERE tgt.ID IS NULL
       OR (
              NVL(tgt.MEMBERID, '') <> NVL(src.MEMBERID, '')
           OR NVL(tgt.MEMBERIDSHORT, '') <> NVL(src.MEMBERIDSHORT, '')
           OR NVL(tgt.EMPLOYER_ID, '') <> NVL(src.EMPLOYER_ID, '')
           OR NVL(tgt.CLIENTID, '') <> NVL(src.CLIENTID, '')
           OR NVL(tgt.FAMILY_ID, '') <> NVL(src.FAMILY_ID, '')
           OR NVL(tgt.PLAN_ID, '') <> NVL(src.PLAN_ID, '')
           OR NVL(tgt.MEMBERRELATIONSHIPCODE_ID, '') <> NVL(src.MEMBERRELATIONSHIPCODE_ID, '')
           OR NVL(tgt.CARDID, '') <> NVL(src.CARDID, '')
           OR NVL(tgt.ALTMEMBERID, '') <> NVL(src.ALTMEMBERID, '')
           OR NVL(tgt.ALTGROUPID, '') <> NVL(src.ALTGROUPID, '')
           OR NVL(tgt.NETWORKPREFIX, '') <> NVL(src.NETWORKPREFIX, '')
       )
),

scd1_updates AS (
    SELECT
        tgt.MEMBER_SK,
        src.ID,
        tgt.MEMBERID,
        tgt.MEMBERIDSHORT,
        tgt.EMPLOYER_ID,
        tgt.CLIENTID,
        tgt.FAMILY_ID,
        tgt.PLAN_ID,
        tgt.MEMBERRELATIONSHIPCODE_ID,
        tgt.CARDID,
        tgt.ALTMEMBERID,
        tgt.ALTGROUPID,
        tgt.NETWORKPREFIX,
        src.FIRST_NAME,
        src.LAST_NAME,
        src.EMAIL_ADDRESS,
        src.PHONE_NUMBER,
        1 AS ISACTIVE,
        CURRENT_DATE() AS LAST_UPDATED,
        NULL AS DATE_INACTIVE
    FROM src
    JOIN active_tgt tgt
        ON src.ID = tgt.ID
    WHERE
        NVL(tgt.MEMBERID, '') = NVL(src.MEMBERID, '')
    AND NVL(tgt.MEMBERIDSHORT, '') = NVL(src.MEMBERIDSHORT, '')
    AND NVL(tgt.EMPLOYER_ID, '') = NVL(src.EMPLOYER_ID, '')
    AND NVL(tgt.CLIENTID, '') = NVL(src.CLIENTID, '')
    AND NVL(tgt.FAMILY_ID, '') = NVL(src.FAMILY_ID, '')
    AND NVL(tgt.PLAN_ID, '') = NVL(src.PLAN_ID, '')
    AND NVL(tgt.MEMBERRELATIONSHIPCODE_ID, '') = NVL(src.MEMBERRELATIONSHIPCODE_ID, '')
    AND NVL(tgt.CARDID, '') = NVL(src.CARDID, '')
    AND NVL(tgt.ALTMEMBERID, '') = NVL(src.ALTMEMBERID, '')
    AND NVL(tgt.ALTGROUPID, '') = NVL(src.ALTGROUPID, '')
    AND NVL(tgt.NETWORKPREFIX, '') = NVL(src.NETWORKPREFIX, '')
    AND (
           NVL(tgt.FIRST_NAME, '') <> NVL(src.FIRST_NAME, '')
        OR NVL(tgt.LAST_NAME, '') <> NVL(src.LAST_NAME, '')
        OR NVL(tgt.EMAIL_ADDRESS, '') <> NVL(src.EMAIL_ADDRESS, '')
        OR NVL(tgt.PHONE_NUMBER, '') <> NVL(src.PHONE_NUMBER, '')
    )
)

SELECT * FROM records_to_insert

UNION ALL

SELECT * FROM scd1_updates