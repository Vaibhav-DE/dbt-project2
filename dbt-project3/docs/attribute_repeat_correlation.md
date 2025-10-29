# Attribute Correlation with Repeat Purchases

## Business Question
Which product attributes most strongly correlate with repeat purchases?

## Approach
1. Identify repeat purchases by customer using order history.
2. Join order data with product variant attributes.
3. Aggregate repeat purchase rates by each attribute (color, size, material, brand, etc).
4. Rank attributes by their correlation with repeat purchase rate.

## Pipeline
- **Staging:** `stg_orders.sql`, `stg_products` flattens orders and products models.
- **Core:** `dim_produt.sql` ,`fct_orders` dimensional models for orders and products.
- **Mart:** `mart_attribute_repeat_correlation.sql` ranks attributes by repeat purchase correlation.

## 📊 Important Columns in Presentation Layer

Each row ideally represents a **product (or variant)** and summarizes repeat-purchase behavior.

### 🔑 Keys / Identifiers
- `product_id`  
- `variant_id`  
- `sku`  
- `product_name`  
- `main_category` (from category hierarchy)  

### 🛍️ Product Attributes
- `brand`  
- `color`  
- `size`  
- `material`  
- `season`  
- `style_pattern`  
- `style_fit`   
- `eco_friendly` (boolean flag)  

### 🔄 Repeat Purchase Metrics
- `total_customers` → customers who bought the product at least once  
- `repeat_customers` → customers with >1 purchase of the same product/variant  
- `repeat_purchase_rate` = `repeat_customers / total_customers`  
---

## 📌 Filter Columns for Dashboards

To enable slicing/dicing in BI dashboards:

- **Time filters**  
  - `order_date`, `order_month`, `order_year`  
- **Category filters**  
  - `main_category`, `subcategory`, `brand`  
- **Attribute filters**  
  - `color`, `size`, `material`, `style_fit`, `eco_friendly`   
---

## Assumptions
- Each order is treated as a unique purchase event; repeat purchases are defined as any order after the first for a given customer.
- Product and variant attributes are assumed to be clean and standardized in the staging/core layers.
- Only completed orders are considered for repeat purchase analysis .
- Customers with only one purchase are not counted as repeat purchasers.
- Orders and product data are assumed to be deduplicated and joined correctly by keys.
- Missing or NULL attribute values are excluded from correlation calculations.



