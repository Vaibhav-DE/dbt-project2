# Funnel Conversion Rates: New vs Returning Customers

## Business Question
How does the purchase funnel differ between new and returning customers? (derive funnel conversion rates)

## Approach
1. Extract relevant funnel events from the session table (`stg_raw_sessions`).
2. Identify customer type (new vs returning) for each session/event.
3. Aggregate funnel step counts by customer type and event type.
4. Calculate stepwise conversion rates for each funnel stage.

## Pipeline
- **Staging:** `stg_sessions.sql` (extract funnel events and customer type)
- **Core:** `fct_sessions` , `fct_session_funnel` (aggregate funnel step counts)
- **Mart:** `mart_funnel_performance.sql` (calculate conversion rates for each funnel step)

## Funnel Steps
- `page_view`
- `product_view`
- `add_to_cart`
- `remove_from_cart`
- `checkout_start`
- `purchase`

## Key Columns for Dashboards
- `new_vs_returning` (customer type)
- `event_type` (funnel step)
- `customers` (number of customers at step)
- `step_conversion_rate` (conversion rate from previous step)


## Assumptions
- Funnel steps are ordered as: page_view → product_view → add_to_cart → remove_from_cart → checkout_start → purchase.
- Each session is counted once per funnel step.
- Customer type is determined from session attributes.
- Only sessions with relevant funnel events are included.
- Data cleaning and deduplication are handled in staging.

