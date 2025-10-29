{{ config(
    materialized='table'
) }}

with funnel as (
    select 
    funnel_sk,
    customer_type,
        device_type,
        browser,
        customer_segment,
        utm_source,
        utm_medium,
        referrer,

        page_viewers,
        product_viewers,
        add_to_cart_users,
        checkout_starters,
        purchasers
    from {{ ref('fct_session_funnel') }}
)

select
    funnel_sk,
    customer_type,
 

    page_viewers,
    product_viewers,
    add_to_cart_users,
    checkout_starters,
    purchasers,

    -- Conversion rates
    safe_divide(product_viewers, page_viewers) as product_view_rate,        -- PV / Page Views
    safe_divide(add_to_cart_users, product_viewers) as add_to_cart_rate,    -- ATC / PV
    safe_divide(checkout_starters, add_to_cart_users) as checkout_rate,     -- Checkout / ATC
    safe_divide(purchasers, checkout_starters) as purchase_rate,            -- Purchase / Checkout
    safe_divide(purchasers, page_viewers) as overall_conversion_rate,
       device_type,
    browser,
    customer_segment,
    utm_source,
    utm_medium,
    referrer
from funnel
