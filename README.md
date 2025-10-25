From Raw Data to Insights — My Amazon Data Cleaning & Analysis Journey

Over the past few days, I worked on a mini project to strengthen my SQL Data Cleaning and Analysis skills using real-world data from Amazon products 🛒.
The goal was simple: turn messy raw data into clean, structured, and analyzable information 📈

🧹 Step 1: Data Cleaning

The dataset initially had several issues — weird characters, missing values, and inconsistent formats.

Here’s what I did:

Removed encoding errors (â, ‚¹) that appeared instead of the currency symbol.

Removed commas from numeric values (e.g., 1,299 → 1299).

Trimmed spaces and converted price columns (discounted_price, actual_price) to FLOAT.

Split the category column into two:

category_main → main product category

product_type → specific item type

Dropped unnecessary columns like image and product links.

🧮 Step 2: Handling Missing & Duplicate Data

To ensure accuracy:

Replaced empty strings and NULL values in key columns.

Used a CTE with ROW_NUMBER() to identify and remove duplicate rows based on product_id, user_id, and review_id.

💰 Step 3: Discount & Rating Analysis

I created new columns to better understand customer behavior:

Discount Class:

Low (0–10%)

Medium (10–50%)

High (50%+)

Rating Group: categorized into numerical ranges.

Rating Category:

High (≥4⭐)

Medium (3–3.9⭐)

Low (<3⭐)

📊 Step 4: Key Insights

Some interesting findings from the data:

The highest-priced products mostly came from Electronics and Home Appliances.

The biggest discounts appeared in Fashion and Beauty categories.

High discounts didn’t always mean high ratings — price isn’t everything 😉

Most active users were found in Accessories and Smart Devices.

💡 Step 5: What I Learned

This project taught me a lot about:

Handling messy datasets (encoding issues, data type conversions).

Using SQL functions like REPLACE(), CHARINDEX(), ROW_NUMBER(), and TRY_CAST().

Thinking analytically — turning raw data into meaningful insights.
