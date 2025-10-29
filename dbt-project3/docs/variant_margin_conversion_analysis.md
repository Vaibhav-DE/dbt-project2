# Product Variant Margin and Conversion Rate Analysis

## What Are We Trying To Do?
We want to find out which product versions (like a red shirt, size M) make the most money (margin) and which ones are bought most often after people look at them (conversion rate).

## Steps 

### 1. Get the Data Ready 
- Clean up the orders and sessions tables so all the information is neat and easy to use.
- Make sure every order and every website visit is in the right format.
- **Convert all order timestamps to UTC** so that time comparisons are correct. (We assume the original order time is in 'America/New_York' timezone.)

### 2. Find Out How Much Money Each Variant Makes (Margin)
- For every product variant, look at all the times it was sold.
- For each sale, find out how much money was made (margin = (price - cost) / price).
- Add up all the margins and find the average for each variant.

### 3. Find Out How Many People Looked and Bought (Conversion Rate)
- For every product variant, count how many different people looked at it (product_view events).
- Count how many different people actually bought it (from orders).
- Conversion rate = (number of people who bought) / (number of people who looked).

### 4. Put It All Together (Mart)
- Make a table that shows, for each product variant:
  - The average margin
  - The conversion rate
- Sort the table so the best variants are at the top!

### 5. Show the Results (Presentation)
- Make a chart or table to show which product variants are the best at making money and getting bought.
## Important Metrics to expose in the Presentation Layer
- Total Revenue (SUM(price * qty))

- Total Cost (SUM(cost * qty))
- Total Margin Amount (SUM(price - cost))
- Margin % ((SUM(price - cost) / SUM(price)))
- Orders Count (number of completed orders)
- Units Sold (sum of qty)
- Conversion Rate (orders / visits or orders / product_views)

# Dashboard Filters for Product Variant Performance

## 1. Date Range
- Filter by **`order_date`** or **`first_seen_date`**  
- Options: **daily / weekly / monthly**

## 2. Category / Sub-category
- Example: *Shoes → Sneakers → Running shoes*

## 3. Product Variant Attributes
- `color`  
- `size`      

## Assumptions (Things We Believe Are True)
- If a person looks at a product more than once, we only count them once for conversion rate.
- We use the margin from the order item, or calculate it as (price - cost) / price if not given.
- We only use orders and views where the variant ID is not missing.
- We ignore cancelled or returned orders.
- All order timestamps are converted to UTC for consistency, and we assume the source timezone is 'America/New_York'.

## What Models Do We Need?
1. **stg_raw_orders**: Cleaned orders with one row for each item sold.
2. **stg_raw_sessions**: Cleaned sessions with one row for each event.
3. **int_variant_margin**: For each variant, the average margin.
4. **int_variant_conversion**: For each variant, the conversion rate.
5. **mart_variant_performance**: The final table with both margin and conversion rate for each variant.

