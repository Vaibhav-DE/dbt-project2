{{ config(materialized='table') }}

select
    m.variant_id,
    m.product_id,
    m.color,
    m.size,
    m.category,

    -- margin metrics
    sum(m.total_revenue) as total_revenue,
    sum(m.total_cost) as total_cost,
    sum(m.total_margin_amount) as total_margin_amount,
    round(100 * safe_divide(sum(m.total_margin_amount), sum(m.total_revenue))) as margin_pct,
    sum(m.orders_count) as orders_count,
    sum(m.units_sold) as units_sold,

    -- conversion metrics
    coalesce(sum(c.viewers),0) as viewers,
    coalesce(sum(c.purchasers),0) as purchasers,
    safe_divide(sum(c.purchasers), sum(c.viewers)) as conversion_rate
from {{ ref('int_variant_margin') }} m
left join {{ ref('int_variant_conversion') }} c
    on m.variant_id = c.variant_id
group by
    m.variant_id,
    m.product_id,
    m.color,
    m.size,
    m.category
