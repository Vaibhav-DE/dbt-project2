# Inventory Turnover by Product Category and Variant

## What Are We Trying To Do?
We want to find out how quickly different product variants and categories are selling out (inventory turnover). This helps us know which products are popular and which ones might be overstocked.

## Steps 

### 1. Get the Data Ready (Staging)
- Clean up the inventory snapshots, orders, and products tables so all the information is neat and easy to use.
- Make sure every inventory record, order, and product is in the right format.

### 2. Calculate Units Sold for Each Variant
- For every product variant, add up all the quantities sold from the orders table.

### 3. Calculate Average Inventory for Each Variant
- For every product variant, find the average quantity on hand from the inventory snapshots table.

### 4. Join with Product Category
- For each variant, get its product category from the products table.

### 5. Calculate Inventory Turnover
- For each category and variant:
  - Inventory Turnover = Units Sold / Average Inventory

### 6. Put It All Together (Mart)
- Make a table that shows, for each product category and variant:
  - Units sold
  - Average inventory
  - Inventory turnover
- Sort the table so the highest turnover is at the top!

### 7. Show the Results (Presentation)
- Make a chart or table to show which product categories and variants are selling fastest.

## Assumptions (Things We Believe Are True)
- We only use completed orders.
- We ignore negative or zero inventory and sales values.
- We use the main category (first in the category hierarchy) for grouping.
- If average inventory is zero, turnover is set to null or zero to avoid division errors.

## What Models Do We Need?
1. **stg_inventory_snapshots**: Cleaned inventory snapshots.
2. **stg_orders**: Cleaned orders with one row for each item sold.
3. **stg_products**: Cleaned products with category and variant info.
4. **fct_orders**: Fact table for orders.
5. **dim_products**: Dimension table for products
6. **mart_inventory_turnover**: The final table with category, variant, units sold, average inventory, and turnover.

