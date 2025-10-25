
select *
from amazon
---------------------------------------------------------
-- Cleaning and formatting discounted_price column
------------------------------------------------------------
-- Remove unwanted 'â' character from discounted_price
UPDATE amazon
SET discounted_price = REPLACE(discounted_price, 'â', '')
WHERE discounted_price LIKE 'â%';

-- Remove currency symbol '‚¹' from discounted_price
UPDATE amazon
SET discounted_price = REPLACE(discounted_price, '‚¹', '')
WHERE discounted_price LIKE '‚¹%';

-- Remove commas from discounted_price (e.g., 1,299 -> 1299)
UPDATE amazon
SET discounted_price = REPLACE(discounted_price, ',', '')
WHERE discounted_price LIKE '%,%';

-- Trim spaces from discounted_price
UPDATE amazon
SET discounted_price = LTRIM(RTRIM(discounted_price));

-- Convert discounted_price column to FLOAT data type
ALTER TABLE amazon
ALTER COLUMN discounted_price FLOAT;


------------------------------------------------------------
-- Cleaning and formatting actual_price column
------------------------------------------------------------
UPDATE amazon
SET actual_price = REPLACE(actual_price, 'â', '')
WHERE actual_price LIKE 'â%';

UPDATE amazon
SET actual_price = REPLACE(actual_price, '‚¹', '')
WHERE actual_price LIKE '‚¹%';

UPDATE amazon
SET actual_price = REPLACE(actual_price, ',', '')
WHERE actual_price LIKE '%,%';

UPDATE amazon
SET actual_price = LTRIM(RTRIM(actual_price));

ALTER TABLE amazon
ALTER COLUMN actual_price FLOAT;


------------------------------------------------------------
-- Splitting category column into category_main and product_type
------------------------------------------------------------
-- Extract the main category (before the first '|')
ALTER TABLE amazon
ADD category_main VARCHAR(255);

UPDATE amazon
SET category_main = LEFT(category, CHARINDEX('|', category) - 1);

-- Extract product type (after the last '|')
ALTER TABLE amazon
ADD product_type VARCHAR(255);

UPDATE amazon
SET product_type = RIGHT(category, CHARINDEX('|', REVERSE(category)) - 1);


------------------------------------------------------------
-- Removing unnecessary columns
------------------------------------------------------------
ALTER TABLE amazon DROP COLUMN img_link;
ALTER TABLE amazon DROP COLUMN product_link;


------------------------------------------------------------
-- Checking for missing values in key columns
------------------------------------------------------------
SELECT *
FROM amazon
WHERE product_id IS NULL OR product_id = ''
   OR rating_count IS NULL OR rating_count = ''
   OR discounted_price IS NULL OR discounted_price = ''
   OR product_name IS NULL OR product_name = ''
   OR category IS NULL OR category = ''
   OR actual_price IS NULL OR actual_price = ''
   OR rating IS NULL OR rating = ''
   OR about_product IS NULL OR about_product = ''
   OR user_id IS NULL OR user_id = ''
   OR review_title IS NULL OR review_title = ''
   OR review_content IS NULL OR review_content = ''
   OR category_main IS NULL OR category_main = ''
   OR product_type IS NULL OR product_type = '';


------------------------------------------------------------
-- Handling specific missing rating_count values for given products
------------------------------------------------------------
UPDATE amazon
SET rating_count = ISNULL(rating_count, '0') 
WHERE product_id IN ('B0B94JPY2N', 'B0BQRJ3C47');


------------------------------------------------------------
-- Fix invalid rating values ('|') by replacing with average rating
------------------------------------------------------------
DECLARE @avg_rating FLOAT;

SELECT @avg_rating = AVG(CAST(rating AS FLOAT))
FROM amazon
WHERE ISNUMERIC(rating) = 1;

UPDATE amazon
SET rating = CAST(@avg_rating AS VARCHAR(10))
WHERE rating = '|';


------------------------------------------------------------
-- Counting total rows in the table
------------------------------------------------------------
SELECT COUNT(*) AS total_rows
FROM amazon;


------------------------------------------------------------
-- Removing duplicate rows based on product_id, user_id, review_id
------------------------------------------------------------
WITH cte_dublicate AS (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY product_id, user_id, review_id ORDER BY (SELECT NULL)) AS rn
    FROM amazon
)
DELETE FROM cte_dublicate
WHERE rn > 1;


------------------------------------------------------------
-- Count distinct main categories
------------------------------------------------------------
SELECT DISTINCT category_main
FROM amazon;


----------------------------------- -------------------------
-- Count products per main category
------------------------------------------------------------
SELECT category_main, COUNT(product_type) AS Count_Of_Product 
FROM amazon
GROUP BY category_main
ORDER BY COUNT(product_type) DESC;


------------------------------------------------------------
-- Top 5 products by highest actual_price
------------------------------------------------------------
SELECT TOP 5
    category_main,
    product_type,
    product_name,
    actual_price
FROM amazon
ORDER BY actual_price DESC;

-- Bottom 5 products by lowest actual_price
SELECT TOP 5
    category_main,
    product_type,
    product_name,
    actual_price
FROM amazon
ORDER BY actual_price;


------------------------------------------------------------
-- Top 2 most expensive products in each category
------------------------------------------------------------
WITH RankedHigh AS (
    SELECT category_main,
           product_type,
           product_name,
           actual_price,
           ROW_NUMBER() OVER (PARTITION BY category_main ORDER BY actual_price DESC) AS rnk
    FROM amazon
)
SELECT category_main,
       product_type,
       product_name,
       actual_price
FROM RankedHigh
WHERE rnk <= 2;


------------------------------------------------------------
-- Classifying discounts into groups
------------------------------------------------------------
ALTER TABLE amazon ADD discount_class VARCHAR(20);

UPDATE amazon
SET discount_class = CASE
    WHEN TRY_CAST(REPLACE(discount_percentage, '%', '') AS FLOAT) >= 0 AND TRY_CAST(REPLACE(discount_percentage, '%', '') AS FLOAT) < 10 THEN 'Low Discount (0-10%)'
    WHEN TRY_CAST(REPLACE(discount_percentage, '%', '') AS FLOAT) >= 10 AND TRY_CAST(REPLACE(discount_percentage, '%', '') AS FLOAT) < 50 THEN 'Medium Discount (10-50%)'
    WHEN TRY_CAST(REPLACE(discount_percentage, '%', '') AS FLOAT) >= 50 THEN 'High Discount (50%+)'
    ELSE 'No Discount'
END;


------------------------------------------------------------
-- Top 10 highest discounts
------------------------------------------------------------
SELECT TOP 10
    category_main,
    product_type,
    product_name,
    discount_percentage,
    actual_price,
    discounted_price,
    discount_class
FROM amazon
ORDER BY discount_percentage DESC;

-- Top 10 lowest discounts
SELECT TOP 10
    category_main,
    product_type,
    product_name,
    discount_percentage,
    actual_price,
    discounted_price,
    discount_class
FROM amazon
ORDER BY discount_percentage;

-- Top 10 lowest non-zero discounts
SELECT TOP 10
    category_main,
    product_type,
    product_name,
    discount_percentage,
    actual_price,
    discounted_price,
    discount_class
FROM amazon
WHERE TRY_CAST(REPLACE(discount_percentage, '%', '') AS FLOAT) > 0
ORDER BY discount_percentage ASC;


------------------------------------------------------------
-- Count number of users who purchased by product type
------------------------------------------------------------
SELECT product_type, COUNT(user_id) AS count_user_SOLD
FROM amazon
GROUP BY product_type
ORDER BY COUNT(user_id) DESC;


------------------------------------------------------------
-- Creating rating group ranges
------------------------------------------------------------
ALTER TABLE amazon ADD rating_group NVARCHAR(30);

UPDATE amazon 
SET rating_group = CASE
    WHEN CAST(rating AS FLOAT) >= 2   AND CAST(rating AS FLOAT) < 2.5 THEN '2.0 - 2.5'
    WHEN CAST(rating AS FLOAT) >= 2.5 AND CAST(rating AS FLOAT) < 3   THEN '2.5 - 3.0'
    WHEN CAST(rating AS FLOAT) >= 3   AND CAST(rating AS FLOAT) < 3.5 THEN '3.0 - 3.5'
    WHEN CAST(rating AS FLOAT) >= 3.5 AND CAST(rating AS FLOAT) < 4   THEN '3.5 - 4.0'
    WHEN CAST(rating AS FLOAT) >= 4   AND CAST(rating AS FLOAT) < 4.5 THEN '4.0 - 4.5'
    WHEN CAST(rating AS FLOAT) >= 4.5 AND CAST(rating AS FLOAT) <= 5  THEN '4.5 - 5.0'
    ELSE 'Out of Rating'
END;


------------------------------------------------------------
-- Creating rating category (High / Medium / Low)
------------------------------------------------------------
ALTER TABLE amazon ADD rating_category NVARCHAR(30);

UPDATE amazon
SET rating_category = CASE
    WHEN TRY_CAST(rating AS FLOAT) >= 4 THEN 'High Rating'
    WHEN TRY_CAST(rating AS FLOAT) >= 3 THEN 'Medium Rating'
    ELSE 'Low Rating'
END;


------------------------------------------------------------
-- Count of products by rating_group
------------------------------------------------------------
SELECT rating_group, COUNT(*) AS total_products
FROM amazon
GROUP BY rating_group
ORDER BY rating_group DESC;


------------------------------------------------------------
-- Count of products by rating category and product type
------------------------------------------------------------
SELECT  
   product_type,
   LEFT(product_name, 70) + '...' AS short_product_name,
   rating_category,
   COUNT(*) AS count_rating
FROM amazon
GROUP BY
   product_type,
   LEFT(product_name, 70),
   rating_category
ORDER BY count_rating DESC;
-----------------------------------
