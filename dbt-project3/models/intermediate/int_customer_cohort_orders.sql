{{ config(materialized='view') }}

with customer_cohort as (
    select
        customer_id,
        date_trunc(cast(signup_ts as date), month) as cohort_month,
        preferred_channel
    from {{ ref('dim_customer') }}
),
orders as (
    select
        order_id,
        customer_id,
        order_ts_utc,
        coalesce(price, 0) * coalesce(qty, 0) as order_revenue,
        utm_source
    from {{ ref('fct_orders') }}
    where status = 'completed'
)

select
    c.cohort_month,
    coalesce(c.preferred_channel, o.utm_source, 'unknown') as acquisition_channel,
    o.customer_id,
    o.order_id,
    o.order_revenue,
    o.order_ts_utc as order_ts
from customer_cohort c
join orders o
    on c.customer_id = o.customer_id
