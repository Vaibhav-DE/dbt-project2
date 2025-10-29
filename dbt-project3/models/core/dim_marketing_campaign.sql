{{ config(
    materialized='incremental',
    unique_key='marketing_key',
    on_schema_change='append_new_columns'
) }}

with base as (

    select
        spend_id,
        campaign_name,
        campaign_source,
        campaign_medium,
        channel,
        ad_copy,
        ad_size,
        ad_format,
        ad_type,
        target_location,
        target_gender,
        target_age_range,
        targeting_keyword
    from {{ ref('stg_marketing_spend') }}

    {% if is_incremental() %}
        -- Only include new marketing spend rows
        where spend_id > (select max(spend_id) from {{ this }})
    {% endif %}

)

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
    campaign_name,
    campaign_source,
    campaign_medium,
    channel,
    ad_copy,
    ad_size,
    ad_format,
    ad_type,
    target_location,
    target_gender,
    target_age_range,
    targeting_keyword
from base
