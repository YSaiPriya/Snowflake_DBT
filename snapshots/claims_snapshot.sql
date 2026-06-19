{% snapshot claims_snapshot %}

{{
    config(
        target_database='PRACTICE_DB',
        target_schema='SNAPSHOTS',
        unique_key='Claim_ID',
        strategy='check',
        check_cols=[
            'Member_Age',
            'Gender',
            'State',
            'Diagnosis_Code',
            'Provider_ID',
            'Provider_Type',
            'Length_of_Stay',
            'Billed_Amount',
            'Approved_Amount',
            'Claim_Date',
            'Fraud_Label',
            'Member_Responsibility',
            'Approval_Ratio'
        ]
    )
}}

SELECT *
FROM {{ source('healthcare', 'CLAIMS_RAW') }}

{% endsnapshot %}