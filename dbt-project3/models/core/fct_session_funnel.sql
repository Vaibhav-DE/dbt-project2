{{ config(
    materialized='incremental',
    unique_key='funnel_sk',
    on_schema_change ='append_new_columns'
) }}

with funnel_flags as (
    select
        customer_type,
        device_type,
        browser,
        customer_segment,
        utm_source,
        utm_medium,
        referrer,
        session_id,
        date(min(event_ts)) as session_date,

        -- Funnel flags
        countif(event_type = 'page_view') > 0 as did_page_view,
        countif(event_type = 'product_view') > 0 as did_product_view,
        countif(event_type = 'add_to_cart') > 0 as did_add_to_cart,
        countif(event_type = 'checkout') > 0 as did_checkout,
        countif(event_type = 'purchase') > 0 as did_purchase
    from {{ ref('fct_sessions') }}
    group by
        customer_type,
        device_type,
        browser,
        customer_segment,
        utm_source,
        utm_medium,
        referrer,
        session_id
),

funnel_counts as (
    select
        customer_type,
        device_type,
        browser,
        customer_segment,
        utm_source,
        utm_medium,
        referrer,
        session_date,

        count(distinct case when did_page_view then session_id end) as page_viewers,
        count(distinct case when did_product_view then session_id end) as product_viewers,
        count(distinct case when did_add_to_cart then session_id end) as add_to_cart_users,
        count(distinct case when did_checkout then session_id end) as checkout_starters,
        count(distinct case when did_purchase then session_id end) as purchasers
    from funnel_flags
    group by
        customer_type,
        device_type,
        browser,
        customer_segment,
        utm_source,
        utm_medium,
        referrer,
        session_date
)

select
    {{ dbt_utils.generate_surrogate_key([
        'customer_type',
        'device_type',
        'browser',
        'customer_segment',
        'utm_source',
        'utm_medium',
        'referrer'
    ]) }} as funnel_sk,

    coalesce(customer_type, 'unknown')      as customer_type,
coalesce(device_type, 'unknown')        as device_type,
coalesce(browser, 'unknown')            as browser,
coalesce(customer_segment, 'unknown')   as customer_segment,
coalesce(utm_source, 'unknown')         as utm_source,
coalesce(utm_medium, 'unknown')         as utm_medium,
coalesce(referrer, 'unknown')           as referrer,
    session_date,


    page_viewers,
    product_viewers,
    add_to_cart_users,
    checkout_starters,
    purchasers
from funnel_counts 

