{{ config(
    materialized='table',
    description='First-order cohort model with retention and revenue by acquisition channel'
) }}

-- Step 1: identify each customer's first order month
with first_order as (
    select
        customer_id,
        date_trunc(date(min(order_ts_utc)), month) as first_order_month,
    from {{ ref('fct_orders') }}
    group by customer_id
),

-- Step 2: attach acquisition_channel and keep only first-order customers
customers as (
    select
        f.customer_id,
        f.first_order_month,
        coalesce(c.preferred_channel, 'unknown') as acquisition_channel
    from first_order f
    left join {{ ref('dim_customer') }} c
        on f.customer_id = c.customer_id
),

-- Step 3: all orders joined with first_order cohort
orders as (
    select
        o.customer_id,
        date_trunc(date(o.order_ts_utc), month) as order_month,
        coalesce(o.price, 0) * coalesce(o.qty, 0) as revenue,
        c.first_order_month,
        c.acquisition_channel
    from {{ ref('fct_orders') }} o
    join customers c
        on o.customer_id = c.customer_id
),

-- Step 4: cohort size (denominator)
cohort_sizes as (
    select
        first_order_month as cohort_month,
        acquisition_channel,
        count(distinct customer_id) as cohort_size
    from customers
    group by 1,2
),

-- Step 5: active customers and revenue by month_diff
cohort_activity as (
    select
        c.first_order_month as cohort_month,
        c.acquisition_channel,
        date_diff(o.order_month, c.first_order_month, month) as month_diff,
        count(distinct c.customer_id) as active_customers,
        sum(o.revenue) as total_revenue
    from customers c
    join orders o
        on c.customer_id = o.customer_id
    group by 1,2,3
),

-- Step 6: generate month_diff grid (0-11)
month_seq as (
    select x as month_diff
    from unnest(generate_array(0,11)) x
),

grid as (
    select
        cs.cohort_month,
        cs.acquisition_channel,
        ms.month_diff,
        cs.cohort_size
    from cohort_sizes cs
    cross join month_seq ms
)

-- Step 7: final output
select
    format_date('%Y-%m', g.cohort_month) as cohort_month,
    g.acquisition_channel,
    g.month_diff,
    g.cohort_size,
    coalesce(ca.active_customers, 0) as active_customers,
    coalesce(ca.total_revenue, 0) as total_revenue,
    safe_divide(coalesce(ca.active_customers, 0), g.cohort_size) as retention_rate
from grid g
left join cohort_activity ca
    on g.cohort_month = ca.cohort_month
   and g.acquisition_channel = ca.acquisition_channel
   and g.month_diff = ca.month_diff
order by cohort_month, acquisition_channel, month_diff
