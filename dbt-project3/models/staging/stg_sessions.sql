{{ config(
    materialized = 'incremental',
    unique_key   = 'session_id'
  ,    on_schema_change='append_new_columns'

) }}

with source as (
    select
        session_id,
        customer_id,
        device_type,
        browser,
        ip_address,
        session_ts,
        utm_source,
        utm_medium,
        utm_campaign,
        session_attributes,
        events
    from {{ source('raw', 'raw_sessions') }}
    where session_id is not null
      {% if is_incremental() %}
        and session_ts > (select max(session_ts) from {{ this }})
      {% endif %}
),

-- Flatten repeated events
events_flat as (
    select
        -- Session identifiers
        s.session_id,
        s.customer_id,

        -- Device + session attributes
        lower(trim(s.device_type)) as device_type,
        lower(trim(s.browser)) as browser,
        s.ip_address,
        cast(s.session_ts as timestamp) as session_ts_utc,

        -- UTM tracking
        lower(trim(s.utm_source)) as utm_source,
        lower(trim(s.utm_medium)) as utm_medium,
        lower(trim(s.utm_campaign)) as utm_campaign,

        -- Session attributes
        lower(trim(s.session_attributes.new_vs_returning)) as customer_type,
        lower(trim(s.session_attributes.customer_segment)) as customer_segment,
        s.session_attributes.pages_viewed,
        s.session_attributes.duration_seconds,
        s.session_attributes.entry_page,
        s.session_attributes.exit_page,

        -- Event-level
        e.event_ts,
        lower(trim(e.event_type)) as event_type,
        e.page_url,
        e.product_id,
        e.variant_id,
    e.event_properties.referrer as referrer,
    e.event_properties.order_id as order_id,

        -- Checkout details
        e.event_properties.checkout_details.promo_applied as promo_applied,
        e.event_properties.checkout_details.cart_abandonment as cart_abandonment,
        lower(trim(e.event_properties.checkout_details.shipping_method)) as shipping_method,
        lower(trim(e.event_properties.checkout_details.payment_method)) as payment_method,
        e.event_properties.checkout_details.step as checkout_step,

        -- Cart details
        e.event_properties.cart_details.added_from as cart_added_from,
        e.event_properties.cart_details.cart_value,
        e.event_properties.cart_details.price as cart_price,
        e.event_properties.cart_details.cart_size,
        e.event_properties.cart_details.quantity,

        -- View details
        e.event_properties.view_details.variant_switches,
        e.event_properties.view_details.images_viewed,
        e.event_properties.view_details.scrolled_percent,
        e.event_properties.view_details.time_spent,

        -- Funnel details
        e.event_properties.funnel_position.step_number,
        e.event_properties.funnel_position.step_name,
        e.event_properties.funnel_position.previous_step,
        e.event_properties.funnel_position.next_step,
        e.event_properties.funnel_position.time_since_previous,

        -- Event metrics
        e.event_properties.total as event_total

    from source s,
    unnest(events) as e
)

select
    session_id,
    customer_id,
    device_type,
    browser,
    ip_address,
    session_ts_utc,
    utm_source,
    utm_medium,
    utm_campaign,
    customer_type,
    customer_segment,
    pages_viewed,
    duration_seconds,
    entry_page,
    exit_page,
    event_ts,
    event_type,
    page_url,
    product_id,
    variant_id,
    referrer,
    order_id,
    promo_applied,
    cart_abandonment,
    shipping_method,
    payment_method,
    checkout_step,
    cart_added_from,
    cart_value,
    cart_price,
    cart_size,
    quantity,
    variant_switches,
    images_viewed,
    scrolled_percent,
    time_spent,
    step_number,
    step_name,
    previous_step,
    next_step,
    time_since_previous,
    event_total
from events_flat
{% if is_incremental() %}
  where event_ts > (select max(event_ts) from {{ this }})
{% endif %}
