# Customer Lifetime Value (LTV) by Acquisition Channel and Cohort

## Business Question
What is the customer lifetime value by acquisition channel and cohort?

## Approach
1. Join orders with customer data to get acquisition channel and cohort (signup month).
2. Calculate total revenue per customer (LTV) and aggregate by channel and cohort.
3. Provide filters for marketing source, cohort, demographics, and region for dashboarding.

## Key Columns for Dashboards
- `cohort_month` (customer signup cohort)
- `source_channel`, `utm_source`, `utm_medium`, `utm_campaign` (acquisition channels)
- `customers` (number of customers in group)
- `total_orders` (total orders in group)
- `total_revenue` (total LTV for group)
- `avg_ltv_per_customer` (average LTV per customer)


## Models Used
- `stg_orders.sql` (staging orders)
- `stg_customers.sql` (staging customers)
- `fct_orders.sql` and `fct_customer.sql`
- `int_customer_cohort_orders.sql` (intermediate: customer, cohort and order aggregation)
- `mart_cohort_channel_clv.sql` (mart: cohort/channel CLV summary)

## Assumptions
- LTV is calculated as the sum of order revenue per customer.
- Cohort is based on the month of customer signup.
- Only completed orders are included (if filtered in staging).
- Demographic and channel fields are assumed to be clean and standardized.
- Customers with no orders are excluded from LTV calculations.
- All joins are on deduplicated, cleaned keys.
- Acquisition channel is determined by `source_channel` or `utm_source` (fallback to 'unknown' if missing).
- Only orders with valid `order_id` and `customer_id` are included.
- Revenue is calculated as `price * qty` from the orders model.
- The pipeline assumes all staging models have already handled data cleaning, deduplication, and type standardization.
- The mart model aggregates at the cohort and acquisition channel level for dashboarding.


