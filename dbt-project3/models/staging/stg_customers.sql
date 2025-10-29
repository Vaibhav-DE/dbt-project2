-- stg_raw_customers_flat.sql
{{ 
    config(
        materialized='incremental',
        unique_key='customer_id',
            on_schema_change='append_new_columns'

    )
}}

with cleaned as (
    select
        -- Identifiers
        trim(customer_id) as customer_id,

        -- Names
        lower(trim(profile.first_name)) as first_name,
        lower(trim(profile.last_name)) as last_name,

        -- Phones
        array(
            select cleaned_number
            from (
                select
                    regexp_replace(
                        regexp_replace(phone, r'[xX].*$', ''),
                        r'[-.()\s]', ''
                    ) as no_ext_sep
                from unnest(profile.phones) as phone
            ) step1
            cross join unnest([
                case
                    when left(step1.no_ext_sep,3)='001' then concat('+1', substr(step1.no_ext_sep,4))
                    when left(step1.no_ext_sep,1)='+' then regexp_replace(step1.no_ext_sep, r'[^\d+]', '')
                    else step1.no_ext_sep
                end
            ]) as cleaned_number
            where regexp_contains(cleaned_number, r'^\+?[0-9]{7,15}$')
        ) as valid_phones,

        -- Single canonical phone
        (
            select cleaned_number
            from (
                select
                    regexp_replace(
                        regexp_replace(phone, r'[xX].*$', ''),
                        r'[-.()\s]', ''
                    ) as no_ext_sep
                from unnest(profile.phones) as phone
            ) step1
            cross join unnest([
                case
                    when left(step1.no_ext_sep,3)='001' then concat('+1', substr(step1.no_ext_sep,4))
                    when left(step1.no_ext_sep,1)='+' then regexp_replace(step1.no_ext_sep, r'[^\d+]', '')
                    else step1.no_ext_sep
                end
            ]) as cleaned_number
            where regexp_contains(cleaned_number, r'^\+?[0-9]{7,15}$')
            limit 1
        ) as cleaned_number,

        -- Emails
        profile.emails as emails,

        -- Demographics
        profile.demographics.gender as gender,
        profile.demographics.age_range as age_range,
        profile.demographics.location_data.timezone as timezone,
        profile.demographics.location_data.region as region,
        profile.demographics.location_data.city_tier as city_tier,

        -- Address
        address.zip as zip,
        address.country as country,
        address.state as state,
        address.city as city,
        address.street as street,

        -- Other fields
        signup_ts,
        marketing_preferences.channels as marketing_channels,
        marketing_preferences.unsubscribed_channels as unsubscribed_channels,
        marketing_preferences.frequency as marketing_frequency,
        marketing_preferences.interests as marketing_interests,
        marketing_preferences.preferred_channel as preferred_channel,
        first_seen_date,

        -- Deduplication
        row_number() over (partition by customer_id) as row_num

    from {{ source('raw', 'raw_customer') }}
    where customer_id is not null
      and (is_deleted is null or is_deleted = false)
)

select
    customer_id,
    first_name,
    last_name,
    valid_phones,
    cleaned_number,
    emails,
    gender,
    age_range,
    timezone,
    region,
    city_tier,
    zip,
    country,
    state,
    city,
    street,
    signup_ts,
    marketing_channels,
    unsubscribed_channels,
    marketing_frequency,
    marketing_interests,
    preferred_channel,
    first_seen_date
from cleaned
where row_num = 1

{% if is_incremental() %}
  and signup_ts > (select max(signup_ts) from {{ this }})
{% endif %}
