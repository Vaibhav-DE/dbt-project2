{{ config(
    materialized='incremental',
    unique_key='marketing_key',
    on_schema_change='append_new_columns'

) }}

select 
    spend_id,
    {{ dbt_utils.generate_surrogate_key([
        'spend_id',
        'campaign_name',
        'target_location',
        'target_gender',
        'target_age_range',
        'targeting_keyword'
    ]) }} as marketing_key,
    spend_amount,
    clicks,
    impressions,
    spend_date,
from {{ ref('stg_marketing_spend') }}
