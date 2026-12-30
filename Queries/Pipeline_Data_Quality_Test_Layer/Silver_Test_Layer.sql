
/******************************************************************

SCRIPT NAME: SILVER TEST LAYER

DESCRIPTION: DATA QUALITY CHECKS

DATA SOURCE: bronze.website_orders, bronze.mobile_app_transactions

*******************************************************************/


/*******************************************************************
CHECK DATA QUALITY FOR [TEXT DATA TYPE] IN: bronze.website_orders

COLUMN NAMES:	order_id, customer_email, customer_name, product_id, 
				product_name, category, order_status, payment_method, 
				shipping_address, country, currency

THINGS TO CHECK FOR:	completeness(null count),
						empty strings and whitespace-only values
						leading and trailing spaces
						multiple consecutive internal spaces
						special characters and non-alphanumeric content
						Non-ASCII and encoding problems (e.g Ã©, ?, �)
						placeholder and junk values like(n/a, na, null, none, unknown,_, __, nil etc..)
						unexpected content type(nums in a name field)
						format and pattern validation (email, phone)
						distinct values and frequency (spelling variants)
						duplicates,exact and after normalization


						
********************************************************************/

SELECT *
FROM bronze.website_orders



-- check for completeness(null count)
SELECT 
COUNT(*)													AS total_row_count,
SUM(CASE WHEN order_id IS NULL THEN 1 ELSE 0 END)			AS null_count_order_id,
SUM(CASE WHEN customer_email IS NULL THEN 1 ELSE 0 END)		AS null_count_customer_email,
SUM(CASE WHEN customer_name IS NULL THEN 1 ELSE 0 END)		AS null_count_customer_name,
SUM(CASE WHEN product_id IS NULL THEN 1 ELSE 0 END)			AS null_count_product_id,
SUM(CASE WHEN product_name IS NULL THEN 1 ELSE 0 END)		AS null_count_product_name,
SUM(CASE WHEN category IS NULL THEN 1 ELSE 0 END)			AS null_count_category,
SUM(CASE WHEN order_status IS NULL THEN 1 ELSE 0 END)		AS null_count_order_status,
SUM(CASE WHEN payment_method IS NULL THEN 1 ELSE 0 END)		AS null_count_payment_method,
SUM(CASE WHEN shipping_address IS NULL THEN 1 ELSE 0 END)	AS null_count_shipping_address,
SUM(CASE WHEN country IS NULL THEN 1 ELSE 0 END)			AS null_count_country,
SUM(CASE WHEN currency IS NULL THEN 1 ELSE 0 END)			AS null_count_currency

FROM bronze.website_orders

-- check for empty strings and whitespace-only values
SELECT 
COUNT(*)																				AS total_row_count,
SUM(CASE WHEN order_id IS NOT NULL AND TRIM(order_id) ='' THEN 1 ELSE 0 END)			AS emptystring_count_order_id,
SUM(CASE WHEN customer_email IS NOT NULL AND TRIM(customer_email) ='' THEN 1 ELSE 0 END)AS emptystring_count_customer_email,
SUM(CASE WHEN customer_name IS NOT NULL AND TRIM(customer_name) ='' THEN 1 ELSE 0 END)	AS emptystring_count_customer_name,
SUM(CASE WHEN product_id IS NOT NULL AND TRIM(order_id) ='' THEN 1 ELSE 0 END)			AS emptystring_count_product_id,
SUM(CASE WHEN product_name IS NOT NULL AND TRIM(order_id) ='' THEN 1 ELSE 0 END)		AS emptystring_count_product_name,
SUM(CASE WHEN category IS NOT NULL AND TRIM(order_id) ='' THEN 1 ELSE 0 END)			AS emptystring_count_category,
SUM(CASE WHEN order_status IS NOT NULL AND TRIM(order_id) ='' THEN 1 ELSE 0 END)		AS emptystring_count_order_status,
SUM(CASE WHEN payment_method IS NOT NULL AND TRIM(order_id) ='' THEN 1 ELSE 0 END)		AS emptystring_count_payment_method,
SUM(CASE WHEN shipping_address IS NOT NULL AND TRIM(order_id) ='' THEN 1 ELSE 0 END)	AS emptystring_count_shipping_address,
SUM(CASE WHEN country IS NOT NULL AND TRIM(order_id) ='' THEN 1 ELSE 0 END)				AS emptystring_count_country,
SUM(CASE WHEN currency IS NOT NULL AND TRIM(order_id) ='' THEN 1 ELSE 0 END)			AS emptystring_count_currency
FROM bronze.website_orders


--check for leading and trailing spaces
SELECT 
COUNT(*)																					AS total_row_count,
SUM(CASE WHEN order_id != TRIM(order_id) THEN 1 ELSE 0 END)									AS untrimmed_count_order_id,
SUM(CASE WHEN customer_email != TRIM(order_id) THEN 1 ELSE 0 END)							AS untrimmed_count_customer_email,
SUM(CASE WHEN customer_name != TRIM(customer_name) THEN 1 ELSE 0 END)						AS untrimmed_count_customer_name,
SUM(CASE WHEN product_id !=  TRIM(product_id) THEN 1 ELSE 0 END)							AS untrimmed_count_product_id,
SUM(CASE WHEN product_name !=  TRIM(product_name) THEN 1 ELSE 0 END)						AS untrimmed_count_product_name,
SUM(CASE WHEN category !=  TRIM(category) THEN 1 ELSE 0 END)								AS untrimmed_count_category,
SUM(CASE WHEN order_status !=  TRIM(order_status) THEN 1 ELSE 0 END)						AS untrimmed_count_order_status,
SUM(CASE WHEN payment_method !=  TRIM(payment_method) THEN 1 ELSE 0 END)					AS untrimmed_count_payment_method,
SUM(CASE WHEN shipping_address !=  TRIM(shipping_address) THEN 1 ELSE 0 END)				AS untrimmed_count_shipping_address,
SUM(CASE WHEN country !=  TRIM(country) THEN 1 ELSE 0 END)									AS untrimmed_count_country,
SUM(CASE WHEN currency !=  TRIM(currency) THEN 1 ELSE 0 END)								AS untrimmed_count_currency
FROM bronze.website_orders


--multiple consecutive internal spaces

SELECT 
COUNT(*)																	AS total_row_count,
SUM(CASE WHEN customer_email LIKE '%  %' THEN 1 ELSE 0 END)					AS internalspaces_count_customer_email,
SUM(CASE WHEN customer_name LIKE '%  %' THEN 1 ELSE 0 END)					AS internalspaces_count_customer_name,
SUM(CASE WHEN product_id LIKE '%  %' THEN 1 ELSE 0 END)						AS internalspaces_count_product_id,
SUM(CASE WHEN product_name LIKE '%  %' THEN 1 ELSE 0 END)					AS internalspaces_count_product_name,
SUM(CASE WHEN shipping_address LIKE '%  %' THEN 1 ELSE 0 END)				AS internalspaces_count_shipping_address,
SUM(CASE WHEN country LIKE  '%  %' THEN 1 ELSE 0 END)						AS internalspaces_count_country
FROM bronze.website_orders


--special characters and non-alphanumeric content
SELECT 
COUNT(*)																	    AS total_row_count,
SUM(CASE WHEN order_id  LIKE '%[^A-Za-z0-9 .-~]%' THEN 1 ELSE 0 END)		AS specialchars_count_order_id,
SUM(CASE WHEN customer_email  LIKE '%[^A-Za-z0-9 .-~]%' THEN 1 ELSE 0 END)		AS specialchars_count_customer_email,
SUM(CASE WHEN customer_name  LIKE '%[^A-Za-z0-9 .-~]%' THEN 1 ELSE 0 END)		AS specialchars_count_customer_name,
SUM(CASE WHEN product_id  LIKE '%[^A-Za-z0-9 .-~]%' THEN 1 ELSE 0 END)			AS specialchars_count_product_id,
SUM(CASE WHEN product_name  LIKE '%[^A-Za-z0-9 .-~]%' THEN 1 ELSE 0 END)		AS specialchars_count_product_name,
SUM(CASE WHEN category  LIKE '%[^A-Za-z0-9 .-~]%' THEN 1 ELSE 0 END)			AS specialchars_count_category,
SUM(CASE WHEN order_status  LIKE '%[^A-Za-z0-9 .-~]%' THEN 1 ELSE 0 END)		AS specialchars_count_order_status,
SUM(CASE WHEN payment_method  LIKE '%[^A-Za-z0-9 .-~]%' THEN 1 ELSE 0 END)		AS specialchars_count_payment_method,
SUM(CASE WHEN shipping_address  LIKE '%[^A-Za-z0-9 .-~]%' THEN 1 ELSE 0 END)	AS specialchars_count_shipping_address,
SUM(CASE WHEN country  LIKE '%[^A-Za-z0-9 .-~]%' THEN 1 ELSE 0 END)			    AS specialchars_count_country,
SUM(CASE WHEN currency  LIKE '%[^A-Za-z0-9 .-~]%' THEN 1 ELSE 0 END)			AS specialchars_count_currency
FROM bronze.website_orders


--unexpected content type(nums in a name field)
SELECT 
COUNT(*)															AS total_row_count,
SUM(CASE WHEN order_id  LIKE '%[0-9]%' THEN 1 ELSE 0 END)			AS num_in_text_count_order_id,
SUM(CASE WHEN customer_email  LIKE'%[0-9]%' THEN 1 ELSE 0 END)		AS num_intext_count_customer_email,
SUM(CASE WHEN customer_name  LIKE '%[0-9]%' THEN 1 ELSE 0 END)		AS num_intext_count_customer_name,
SUM(CASE WHEN product_id  LIKE '%[0-9]%' THEN 1 ELSE 0 END)			AS num_intext_count_product_id,
SUM(CASE WHEN product_name  LIKE '%[0-9]%' THEN 1 ELSE 0 END)		AS num_intext_count_product_name,
SUM(CASE WHEN category  LIKE '%[0-9]%' THEN 1 ELSE 0 END)			AS num_intext_count_category,
SUM(CASE WHEN order_status  LIKE '%[0-9]%' THEN 1 ELSE 0 END)		AS num_intext_count_order_status,
SUM(CASE WHEN payment_method  LIKE '%[0-9]%' THEN 1 ELSE 0 END)		AS num_intext_count_payment_method,
SUM(CASE WHEN shipping_address  LIKE '%[0-9]%' THEN 1 ELSE 0 END)	AS num_intext_count_shipping_address,
SUM(CASE WHEN country  LIKE '%[0-9]%' THEN 1 ELSE 0 END)			AS num_intext_count_country,
SUM(CASE WHEN currency  LIKE '%[0-9]%' THEN 1 ELSE 0 END)			AS num_intext_count_currency
FROM bronze.website_orders


--format and pattern validation (email)
SELECT 
SUM(CASE WHEN customer_email NOT LIKE'%_@_%._%' OR customer_email LIKE '%  %' THEN 1 ELSE 0 END)		AS email_validation_count_customer_email
FROM bronze.website_orders

--check for email casing
SELECT 
SUM(CASE WHEN customer_email != LOWER(customer_email) THEN 1 ELSE 0 END)		AS email_validation_count_customer_email
FROM bronze.website_orders




--check distinct values and frequency (spelling variants)
--order_status, payment_method,country, currency 
SELECT DISTINCT order_status
FROM bronze.website_orders
ORDER BY order_status

SELECT DISTINCT payment_method
FROM bronze.website_orders
ORDER BY payment_method

SELECT DISTINCT country
FROM bronze.website_orders
ORDER BY country

SELECT DISTINCT currency
FROM bronze.website_orders
ORDER BY currency

--duplicates,exact and after normalization
SELECT 
COUNT(*)                     AS total_row_count,
order_id, customer_email, customer_name, product_id, 
product_name, category, order_status, payment_method, 
shipping_address, country, currency, order_date, 
quantity, unit_price, total_amount,discount, shipping_cost
FROM bronze.website_orders
GROUP BY order_id, customer_email, customer_name, product_id, 
		 product_name, category, order_status, payment_method, 
		 shipping_address, country, currency, order_date, quantity, unit_price, total_amount,discount, shipping_cost

HAVING COUNT(*) >1
ORDER BY product_id,order_id



SELECT 
DISTINCT text_part
FROM (SELECT
product_id,
CASE 
    WHEN PATINDEX('%[0-9]%',product_id) >0 
        THEN LEFT(product_id, PATINDEX('%[0-9]%',product_id)-1)--PATINDEX RETURNS THE POSITION OF THE 1ST NUM AND SUBSTRACT 1. SO WE HAVE JUST THE TEXT  
        ELSE product_id
END AS text_part
FROM bronze.website_orders) AS distinct_text_part





-- Count by format pattern
SELECT
    CASE
        WHEN product_id LIKE 'PROD-[0-9]%' THEN 'PROD-NNN'
        WHEN product_id LIKE 'prod-[0-9]%' THEN 'prod-NNN'
        WHEN product_id LIKE 'P[0-9]%'     THEN 'PNNN'
        WHEN product_id LIKE 'PROD[0-9]%'  THEN 'PRODNNN'
        ELSE 'OTHER'
    END AS format_pattern,
    COUNT(*) AS record_count
FROM bronze.website_orders
GROUP BY
    CASE
        WHEN product_id LIKE 'PROD-[0-9]%' THEN 'PROD-NNN'
        WHEN product_id LIKE 'prod-[0-9]%' THEN 'prod-NNN'
        WHEN product_id LIKE 'P[0-9]%'     THEN 'PNNN'
        WHEN product_id LIKE 'PROD[0-9]%'  THEN 'PRODNNN'
        ELSE 'OTHER'
    END
ORDER BY record_count DESC;


/******************************************************************
--CHECK DATA QUALITY FOR [DATE DATA TYPE] IN: bronze.website_orders
COLUMN NAME: order_date 

THINGS TO CHECK FOR:	Check the current data type
						Check for NULLs and empty strings
						Check for leading/trailing spaces
                        Check for mixed formats and separators
						Check which values cannot be converted
                        Check for placeholder (sentinel) dates
                        Check for an unwanted time component(this will help us know whether 
                        the time part matters. If all the time part is 00:00:00 then it can be removed)
                        Check for duplicates caused by dates
*******************************************************************/

--Check for NULLs and empty strings
SELECT
COUNT(*) AS count_records,
SUM(CASE WHEN order_date IS NULL THEN 1 ELSE 0 END) AS null_count,
SUM(CASE WHEN TRIM(order_date) = '' THEN 1 ELSE 0 END) AS empty_count
FROM bronze.website_orders

--Check for leading/trailing spaces
SELECT                                                                                                                                                                                                                                            
order_date
FROM bronze.website_orders
WHERE order_date != TRIM(order_date)



--check for mixed formats and separators

SELECT
   COUNT(*)       AS total_row_count,
    CASE
        WHEN order_date LIKE '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]%' THEN 'YYYY-MM-DD'
        WHEN order_date LIKE '[0-9][0-9][0-9][0-9]/[0-9][0-9]/[0-9][0-9]%' THEN 'YYYY/MM/DD'
        WHEN order_date LIKE '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]%' THEN 'DD/MM/YYYY'
        WHEN order_date LIKE '[0-9][0-9]-[A-Z][a-z][a-z]-[0-9][0-9][0-9][0-9]%' THEN 'DD-Mon-YYYY'
        WHEN order_date LIKE '[0-9][0-9].[0-9][0-9].[0-9][0-9][0-9][0-9]%' THEN 'DD.MM.YYYY'
        ELSE 'Others'
    END AS date_variants
FROM bronze.website_orders
GROUP BY
     CASE
        WHEN order_date LIKE '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]%' THEN 'YYYY-MM-DD'
        WHEN order_date LIKE '[0-9][0-9][0-9][0-9]/[0-9][0-9]/[0-9][0-9]%' THEN 'YYYY/MM/DD'
        WHEN order_date LIKE '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]%' THEN 'DD/MM/YYYY'
        WHEN order_date LIKE '[0-9][0-9]-[A-Z][a-z][a-z]-[0-9][0-9][0-9][0-9]%' THEN 'DD-Mon-YYYY'
        WHEN order_date LIKE '[0-9][0-9].[0-9][0-9].[0-9][0-9][0-9][0-9]%' THEN 'DD.MM.YYYY'
        ELSE 'Others'
     END



--Check which values cannot be converted
SELECT 
order_date
FROM bronze.website_orders
WHERE order_date IS NOT NULL
    AND TRIM(order_date) != ''
    AND TRY_CONVERT(date, order_date) IS NULL;



--Check for placeholder (sentinel) dates
SELECT 
order_date
FROM bronze.website_orders
WHERE order_date IN ('1900-01-01', '1899-12-30', '9999-12-31', 'NA')


--Check for an unwanted time component
SELECT 
order_date
FROM bronze.website_orders
WHERE TRY_CAST(order_date AS time) != '00:00:00'


/*******************************************************************
CHECK DATA QUALITY FOR [NUMERIC DATA TYPE] IN: bronze.website_orders

COLUMN NAMES:	quantity, unit_price, total_amount, discount, shipping_cost

THINGS TO CHECK FOR:		check nulls and measure completeness
                            Check the range: min, max, negatives, zeros
                            profile the distribution
                            flag outliers (IQR method)
                            Check consistency with related columns

********************************************************************/

--check nulls and measure completeness
SELECT 
COUNT(*)													AS total_row_count,
SUM(CASE WHEN quantity IS NULL THEN 1 ELSE 0 END)			AS null_count_qty,
SUM(CASE WHEN unit_price IS NULL THEN 1 ELSE 0 END)		    AS null_count_unit_price,
SUM(CASE WHEN total_amount IS NULL THEN 1 ELSE 0 END)		AS null_count_total_amount,
SUM(CASE WHEN discount IS NULL THEN 1 ELSE 0 END)			AS null_count_discount,
SUM(CASE WHEN shipping_cost IS NULL THEN 1 ELSE 0 END)		AS null_count_shipping_cost
FROM bronze.website_orders

--Check the range: min, max, negatives, zeros

SELECT 
MAX(total_amount) AS max_val,
MIN(total_amount) AS min_val,
SUM(CASE WHEN total_amount < 0 THEN 1 ELSE 0 END) AS count_negative_amt,
SUM(CASE WHEN total_amount = 0 THEN 1 ELSE 0 END) AS count_zero_amt
FROM (SELECT 
TRY_CAST(total_amount AS decimal(10,2)) AS total_amount
FROM bronze.website_orders) AS total_amount
WHERE total_amount IS NOT NULL


--profile the distribution
SELECT
DISTINCT
AVG(total_amount) OVER () AS mean_amt,
PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY total_amount) OVER() AS Q1,
PERCENTILE_CONT(0.50) WITHIN GROUP (ORDER BY total_amount) OVER() AS median_Q2,
PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY total_amount) OVER() AS Q3
FROM (SELECT 
TRY_CAST(total_amount AS decimal(10,2)) AS total_amount
FROM bronze.website_orders) AS total_amount
WHERE total_amount IS NOT NULL


--flag outliers (IQR method)
WITH convert_total_amount AS(SELECT 
TRY_CAST(total_amount AS decimal(10,2)) AS total_amount
FROM bronze.website_orders
),

first_third_quartile AS(
SELECT
DISTINCT
PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY total_amount) OVER() AS Q1,
PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY total_amount) OVER() AS Q3
FROM convert_total_amount
WHERE total_amount IS NOT NULL)


SELECT
total_amount,
Q1-1.5*(Q3-Q1) AS first_quart,
Q3+1.5*(Q3-Q1) AS third_quart,
Q1,
Q3
FROM convert_total_amount
CROSS JOIN first_third_quartile
WHERE  total_amount < Q1-1.5*(Q3-Q1)
    OR total_amount > Q3+1.5*(Q3-Q1)


--check consistency with related columns
--quantity, unit_price, total_amount, discount, shipping_cost

WITH sales_metrics AS(SELECT
ISNULL(TRY_CAST(quantity AS INT),0) AS quantity,
ISNULL(TRY_CAST(unit_price AS decimal(10,2)),0) AS unit_price,
ISNULL(TRY_CAST(total_amount AS decimal(10,2)),0) AS total_amount,
ISNULL(TRY_CAST(discount AS decimal(10,2)),0) AS discount,
ISNULL(TRY_CAST(shipping_cost AS decimal(10,2)),0) AS shipping_cost
FROM bronze.website_orders) 


SELECT
total_amount,
ROUND((quantity*unit_price)+shipping_cost-discount,2) AS expected_total_amt,
ABS(total_amount-ROUND((quantity*unit_price)+shipping_cost-discount,2)) AS variance
FROM sales_metrics
WHERE ABS(total_amount-ROUND((quantity*unit_price)+shipping_cost-discount,2)) > 0.01


/*******************************************************************
CHECK DATA QUALITY FOR [TEXT DATA TYPE] IN: bronze.mobile_app_transactions

COLUMN NAMES:	transaction_id, user_email, item_code, item_description, item_category, promo_code
                delivery_status, payment_type, device_type, app_version, region, currency_code

THINGS TO CHECK FOR:	completeness(null count),
						empty strings and whitespace-only values
						leading and trailing spaces
						multiple consecutive internal spaces
						special characters and non-alphanumeric content
						unexpected content type(nums in a name field)
						format and pattern validation (email, phone)
						distinct values and frequency (spelling variants)
						duplicates,exact and after normalization		
********************************************************************/

SELECT 
*
FROM bronze.mobile_app_transactions




-- check for completeness(null count)
SELECT 
COUNT(*)													AS total_row_count,
SUM(CASE WHEN transaction_id IS NULL THEN 1 ELSE 0 END)		AS null_count_transaction_id,
SUM(CASE WHEN user_email IS NULL THEN 1 ELSE 0 END)		    AS null_count_user_email,
SUM(CASE WHEN item_code IS NULL THEN 1 ELSE 0 END)		    AS null_count_item_code,
SUM(CASE WHEN item_description IS NULL THEN 1 ELSE 0 END)	AS null_count_item_description,
SUM(CASE WHEN item_category IS NULL THEN 1 ELSE 0 END)		AS null_count_item_category,
SUM(CASE WHEN promo_code IS NULL THEN 1 ELSE 0 END)			AS null_count_promo_code,
SUM(CASE WHEN delivery_status IS NULL THEN 1 ELSE 0 END)	AS null_count_delivery_status,
SUM(CASE WHEN payment_type IS NULL THEN 1 ELSE 0 END)		AS null_count_payment_type,
SUM(CASE WHEN device_type IS NULL THEN 1 ELSE 0 END)	    AS null_count_device_type,
SUM(CASE WHEN app_version IS NULL THEN 1 ELSE 0 END)		AS null_count_app_version,
SUM(CASE WHEN region IS NULL THEN 1 ELSE 0 END)			    AS null_count_region,
SUM(CASE WHEN currency_code IS NULL THEN 1 ELSE 0 END)		AS null_count_currency_code
FROM bronze.mobile_app_transactions



-- check for empty strings and whitespace-only values
SELECT 
COUNT(*)													                                        AS total_row_count,
SUM(CASE WHEN transaction_id IS NOT NULL AND TRIM(transaction_id) ='' THEN 1 ELSE 0 END)		    AS empty_string_transaction_id,
SUM(CASE WHEN user_email IS NOT NULL AND TRIM(user_email)='' THEN 1 ELSE 0 END)		                AS empty_string_user_email,
SUM(CASE WHEN item_code IS NOT NULL AND TRIM(item_code)='' THEN 1 ELSE 0 END)		                AS empty_string_item_code,
SUM(CASE WHEN item_description IS NOT NULL AND TRIM(item_description)='' THEN 1 ELSE 0 END)	        AS empty_string_item_description,
SUM(CASE WHEN item_category IS NOT NULL AND TRIM(item_category)='' THEN 1 ELSE 0 END)		        AS empty_string_item_category,
SUM(CASE WHEN promo_code IS NOT NULL AND TRIM(promo_code)='' THEN 1 ELSE 0 END)			            AS empty_string_promo_code,
SUM(CASE WHEN delivery_status IS NOT NULL AND TRIM(delivery_status)='' THEN 1 ELSE 0 END)	        AS empty_string_delivery_status,
SUM(CASE WHEN payment_type IS NOT NULL AND TRIM(payment_type)='' THEN 1 ELSE 0 END)		            AS empty_string_payment_type,
SUM(CASE WHEN device_type IS NOT NULL AND TRIM(device_type)='' THEN 1 ELSE 0 END)	                AS empty_string_device_type,
SUM(CASE WHEN app_version IS NOT NULL AND TRIM(app_version)='' THEN 1 ELSE 0 END)		            AS empty_string_app_version,
SUM(CASE WHEN region IS NOT NULL AND TRIM(region)='' THEN 1 ELSE 0 END)			                    AS empty_string_region,
SUM(CASE WHEN currency_code IS NOT NULL AND TRIM(currency_code)='' THEN 1 ELSE 0 END)		        AS empty_string_currency_code
FROM bronze.mobile_app_transactions



--check for leading and trailing spaces

SELECT 
COUNT(*)													                        AS total_row_count,
SUM(CASE WHEN transaction_id != TRIM(transaction_id) THEN 1 ELSE 0 END)		        AS untrimmed_count_transaction_id,
SUM(CASE WHEN user_email != TRIM(user_email) THEN 1 ELSE 0 END)		                AS untrimmed_count_user_email,
SUM(CASE WHEN item_code != TRIM(item_code) THEN 1 ELSE 0 END)		                AS untrimmed_count_item_code,
SUM(CASE WHEN item_description != TRIM(item_description) THEN 1 ELSE 0 END)	        AS untrimmed_count_item_description,
SUM(CASE WHEN item_category != TRIM(item_category)  THEN 1 ELSE 0 END)		        AS untrimmed_count_item_category,
SUM(CASE WHEN promo_code != TRIM(promo_code) THEN 1 ELSE 0 END)	                    AS untrimmed_count_promo_code,
SUM(CASE WHEN delivery_status != TRIM(delivery_status) THEN 1 ELSE 0 END)	        AS untrimmed_count_delivery_status,
SUM(CASE WHEN payment_type != TRIM(payment_type) THEN 1 ELSE 0 END)		            AS untrimmed_count_payment_type,
SUM(CASE WHEN device_type!= TRIM(device_type) THEN 1 ELSE 0 END)	                AS untrimmed_count_device_type,
SUM(CASE WHEN app_version  != TRIM(app_version)THEN 1 ELSE 0 END)		            AS untrimmed_count_app_version,
SUM(CASE WHEN region  != TRIM(region)THEN 1 ELSE 0 END)			                    AS untrimmed_count_region,
SUM(CASE WHEN currency_code  != TRIM(currency_code)THEN 1 ELSE 0 END)		        AS untrimmed_count_currency_code
FROM bronze.mobile_app_transactions


--multiple consecutive internal spaces

SELECT 
COUNT(*)													                AS total_row_count,
SUM(CASE WHEN user_email LIKE '%  %'  THEN 1 ELSE 0 END)		            AS internalspaces_count_user_email,
SUM(CASE WHEN item_description LIKE '%  %' THEN 1 ELSE 0 END)	            AS internalspaces_count_item_description,
SUM(CASE WHEN payment_type LIKE '%  %'  THEN 1 ELSE 0 END)		            AS internalspaces_count_payment_type,
SUM(CASE WHEN region LIKE '%  %'  THEN 1 ELSE 0 END)			            AS internalspaces_count_region,
SUM(CASE WHEN currency_code LIKE '%  %'  THEN 1 ELSE 0 END)		            AS internalspaces_count_currency_code
FROM bronze.mobile_app_transactions



--special characters and non-alphanumeric content
SELECT 
COUNT(*)													                            AS total_row_count,
SUM(CASE WHEN transaction_id LIKE '%[^A-Za-z0-9 .-~@]%' THEN 1 ELSE 0 END)		        AS specialchars_count_transaction_id,
SUM(CASE WHEN user_email LIKE '%[^A-Za-z0-9 .-~@]%' THEN 1 ELSE 0 END)		            AS specialchars_count_user_email,
SUM(CASE WHEN item_code LIKE '%[^A-Za-z0-9 .-~@]%' THEN 1 ELSE 0 END)		            AS specialchars_count_item_code,
SUM(CASE WHEN item_description LIKE '%[^A-Za-z0-9 .-~@]%' THEN 1 ELSE 0 END)	        AS specialchars_count_item_description,
SUM(CASE WHEN item_category LIKE '%[^A-Za-z0-9 .-~@]%'  THEN 1 ELSE 0 END)		        AS specialchars_count_item_category,
SUM(CASE WHEN promo_code LIKE '%[^A-Za-z0-9 .-~@]%' THEN 1 ELSE 0 END)	                AS specialchars_count_promo_code,
SUM(CASE WHEN delivery_status LIKE '%[^A-Za-z0-9 .-~@]%' THEN 1 ELSE 0 END)	            AS specialchars_count_delivery_status,
SUM(CASE WHEN payment_type LIKE '%[^A-Za-z0-9 .-~@]%' THEN 1 ELSE 0 END)		        AS specialchars_count_payment_type,
SUM(CASE WHEN device_type LIKE '%[^A-Za-z0-9 .-~@]%' THEN 1 ELSE 0 END)	                AS specialchars_count_device_type,
SUM(CASE WHEN app_version  LIKE '%[^A-Za-z0-9 .-~@]%'THEN 1 ELSE 0 END)		            AS specialchars_count_app_version,
SUM(CASE WHEN region  LIKE '%[^A-Za-z0-9 .-~@]%'THEN 1 ELSE 0 END)			            AS specialchars_count_region,
SUM(CASE WHEN currency_code  LIKE '%[^A-Za-z0-9 .-~@]%'THEN 1 ELSE 0 END)		        AS specialchars_count_currency_code
FROM bronze.mobile_app_transactions


--unexpected content type(nums in a name field)

SELECT 
COUNT(*)													                AS total_row_count,
SUM(CASE WHEN transaction_id LIKE '%[0-9]%' THEN 1 ELSE 0 END)		        AS num_in_text_count_transaction_id,
SUM(CASE WHEN user_email LIKE '%[0-9]%' THEN 1 ELSE 0 END)		            AS num_in_text_count_user_email,
SUM(CASE WHEN item_code LIKE '%[0-9]%' THEN 1 ELSE 0 END)		            AS num_in_text_count_item_code,
SUM(CASE WHEN item_description LIKE '%[0-9]%' THEN 1 ELSE 0 END)	        AS num_in_text_count_item_description,
SUM(CASE WHEN item_category LIKE '%[0-9]%'  THEN 1 ELSE 0 END)		        AS num_in_text_count_item_category,
SUM(CASE WHEN promo_code LIKE '%[0-9]%' THEN 1 ELSE 0 END)	                AS num_in_text_count_promo_code,
SUM(CASE WHEN delivery_status LIKE '%[0-9]%' THEN 1 ELSE 0 END)	            AS num_in_text_count_delivery_status,
SUM(CASE WHEN payment_type LIKE '%[0-9]%' THEN 1 ELSE 0 END)		        AS num_in_text_count_payment_type,
SUM(CASE WHEN device_type LIKE '%[0-9]%' THEN 1 ELSE 0 END)	                AS num_in_text_count_device_type,
SUM(CASE WHEN app_version  LIKE '%[0-9]%'THEN 1 ELSE 0 END)		            AS num_in_text_count_app_version,
SUM(CASE WHEN region  LIKE '%[0-9]%'THEN 1 ELSE 0 END)			            AS num_in_text_count_region,
SUM(CASE WHEN currency_code  LIKE '%[0-9]%'THEN 1 ELSE 0 END)		        AS num_in_text_count_currency_code
FROM bronze.mobile_app_transactions



--format and pattern validation (email)
SELECT 
SUM(CASE WHEN user_email NOT LIKE'%_@_%._%' OR user_email LIKE '%  %' THEN 1 ELSE 0 END)		AS email_validation_count_user_email
FROM bronze.mobile_app_transactions


--check for email casing
SELECT 
SUM(CASE WHEN user_email != LOWER(user_email) THEN 1 ELSE 0 END)		AS email_validation_count_user_email
FROM bronze.mobile_app_transactions



--check distinct values and frequency (spelling variants)
--delivery_status, payment_type, device_type, app_version, region 
SELECT DISTINCT delivery_status
FROM bronze.mobile_app_transactions
ORDER BY delivery_status

SELECT DISTINCT payment_type
FROM bronze.mobile_app_transactions
ORDER BY payment_type

SELECT DISTINCT device_type
FROM bronze.mobile_app_transactions
ORDER BY device_type

SELECT DISTINCT item_category
FROM bronze.mobile_app_transactions
ORDER BY item_category

--duplicates,exact and after normalization
SELECT 
COUNT(*)                     AS total_row_count,
transaction_id
FROM bronze.mobile_app_transactions
GROUP BY transaction_id
HAVING COUNT(*) >1
ORDER BY transaction_id


--inconsistent item_code format


SELECT 
DISTINCT text_part
FROM (SELECT
item_code,
CASE 
    WHEN PATINDEX('%[0-9]%',item_code) >0
        THEN LEFT(item_code, PATINDEX('%[0-9]%',item_code)-1)
        ELSE item_code
END AS text_part
FROM bronze.mobile_app_transactions) AS distinct_text_part



-- Count by format pattern
SELECT
    CASE
        WHEN item_code LIKE 'MOB-PROD-[0-9]%' THEN 'MOB-PROD-NNN'
        WHEN item_code LIKE 'APP_[0-9]%' THEN 'APP_NNN'
        WHEN item_code LIKE 'APP-[0-9]%' THEN 'APP-NNN'
        WHEN item_code LIKE 'M[0-9]%'  THEN 'MNNN'
        ELSE 'OTHER'
    END AS format_pattern,
    COUNT(*) AS record_count
FROM bronze.mobile_app_transactions
GROUP BY
    CASE
        WHEN item_code LIKE 'MOB-PROD-[0-9]%' THEN 'MOB-PROD-NNN'
        WHEN item_code LIKE 'APP_[0-9]%' THEN 'APP_NNN'
        WHEN item_code LIKE 'APP-[0-9]%' THEN 'APP-NNN'
        WHEN item_code LIKE 'M[0-9]%'  THEN 'MNNN'
        ELSE 'OTHER'
    END
ORDER BY record_count DESC;



/******************************************************************
--CHECK DATA QUALITY FOR [DATE DATA TYPE] IN: bronze.mobile_app_transactions
COLUMN NAME: transaction_timestamp 

THINGS TO CHECK FOR:	Check the current data type
						Check for NULLs and empty strings
						Check for leading/trailing spaces
                        Check for mixed formats and separators
						Check which values cannot be converted
                        Check for placeholder (sentinel) dates
                        Check for an unwanted time component(this will help us know whether 
                        the time part matters. If all the time part is 00:00:00 then it can be removed)
                        Check for duplicates caused by dates
*******************************************************************/

--Check for NULLs and empty strings
SELECT
COUNT(*) AS count_records,
SUM(CASE WHEN transaction_timestamp  IS NULL THEN 1 ELSE 0 END) AS null_count,
SUM(CASE WHEN TRIM(transaction_timestamp) = '' THEN 1 ELSE 0 END) AS empty_count
FROM bronze.mobile_app_transactions


--Check for leading/trailing spaces
SELECT                                                                                                                                                                                                                                            
transaction_timestamp
FROM bronze.mobile_app_transactions
WHERE transaction_timestamp != TRIM(transaction_timestamp)


--check for mixed formats and separators



SELECT
  COUNT(*)       AS total_row_count,
   --transaction_timestamp,
    CASE
        WHEN transaction_timestamp LIKE '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]%' THEN 'YYYY-MM-DD HH:MM:SS'
        WHEN transaction_timestamp LIKE '[0-9][0-9][0-9][0-9]/[0-9][0-9]/[0-9][0-9]%' THEN 'YYYY/MM/DD HH:MM:SS'
        WHEN transaction_timestamp LIKE '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]%' THEN 'MM/DD/YYYY HH:MM:SS'
        WHEN transaction_timestamp LIKE '[0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]%' THEN 'M/DD/YYYY HH:MM'
        WHEN transaction_timestamp LIKE '[0-9]/[0-9]/[0-9][0-9][0-9][0-9]%' THEN 'M/D/YYYY HH:MM'
        WHEN transaction_timestamp LIKE '[0-9][0-9]/[0-9]/[0-9][0-9][0-9][0-9]%' THEN 'MM/D/YYYY HH:MM'
        WHEN TRY_CAST(transaction_timestamp AS BIGINT) IS NOT NULL THEN 'Unix timestamp' --UNIX TIMESTAMP IS A WATCH THAT STARTED IN 1970 AND NEVER STOPPED
        ELSE 'Unknown'
    END AS date_variants
FROM bronze.mobile_app_transactions
GROUP BY
    CASE
        WHEN transaction_timestamp LIKE '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]%' THEN 'YYYY-MM-DD HH:MM:SS'
        WHEN transaction_timestamp LIKE '[0-9][0-9][0-9][0-9]/[0-9][0-9]/[0-9][0-9]%' THEN 'YYYY/MM/DD HH:MM:SS'
        WHEN transaction_timestamp LIKE '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]%' THEN 'DD/MM/YYYY HH:MM:SS'
        WHEN transaction_timestamp LIKE '[0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]%' THEN 'M/DD/YYYY HH:MM'
        WHEN transaction_timestamp LIKE '[0-9]/[0-9]/[0-9][0-9][0-9][0-9]%' THEN 'M/D/YYYY HH:MM'
        WHEN transaction_timestamp LIKE '[0-9][0-9]/[0-9]/[0-9][0-9][0-9][0-9]%' THEN 'MM/D/YYYY HH:MM'
        WHEN TRY_CAST(transaction_timestamp AS BIGINT) IS NOT NULL THEN 'Unix timestamp' --UNIX TIMESTAMP IS A WATCH THAT STARTED IN 1970 AND NEVER STOPPED
        ELSE 'Unknown'
    END



    /*SELECT 
    transaction_timestamp,
    CASE
        WHEN transaction_timestamp LIKE '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]%' 
        THEN CONVERT(DATETIME, LEFT(transaction_timestamp, CHARINDEX(':', transaction_timestamp)-2), 101)
    END AS YEAR_PART
    FROM bronze.mobile_app_transactions*/

    SELECT 
    transaction_timestamp
    FROM bronze.mobile_app_transactions
    WHERE TRIM(transaction_timestamp) LIKE '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]%'


    SELECT 
    transaction_timestamp,
    CASE
        WHEN transaction_timestamp LIKE '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]%' 
        THEN LEFT(transaction_timestamp,LEN(transaction_timestamp) - CHARINDEX('',REVERSE(transaction_timestamp))+1)
    END AS DATE_PART
    FROM bronze.mobile_app_transactions

--Check which values cannot be converted
SELECT 
COUNT(*) AS count_records,
SUM(CASE
    WHEN transaction_timestamp IS NOT NULL
    AND TRIM(transaction_timestamp) != ''
    AND TRY_CONVERT(date, transaction_timestamp) IS NULL THEN 1 ELSE 0 END) AS COUNT_UNCOVERTIBLE_DATE
FROM bronze.mobile_app_transactions
/*WHERE transaction_timestamp IS NOT NULL
    AND TRIM(transaction_timestamp) != ''
    AND TRY_CONVERT(date, transaction_timestamp) IS NULL;*/



--Check for placeholder (sentinel) dates
SELECT 
transaction_timestamp
FROM bronze.mobile_app_transactions
WHERE transaction_timestamp IN ('1900-01-01', '1899-12-30', '9999-12-31', 'NA')







/*******************************************************************
CHECK DATA QUALITY FOR [NUMERIC DATA TYPE] IN: bronze.mobile_app_transactions

COLUMN NAMES:	qty, price, gross_total, delivery_fee

THINGS TO CHECK FOR:		check nulls and measure completeness
                            Check the range: min, max, negatives, zeros
                            profile the distribution
                            flag outliers (IQR method)
                            Check consistency with related columns

********************************************************************/

SELECT*
FROM bronze.mobile_app_transactions


--check nulls and measure completeness
SELECT 
COUNT(*)												AS total_row_count,
SUM(CASE WHEN qty IS NULL THEN 1 ELSE 0 END)			AS null_count_qty,
SUM(CASE WHEN price IS NULL THEN 1 ELSE 0 END)		    AS null_count_price,
SUM(CASE WHEN gross_total IS NULL THEN 1 ELSE 0 END)	AS null_count_gross_total,
SUM(CASE WHEN delivery_fee IS NULL THEN 1 ELSE 0 END)	AS null_count_deliveryfee
FROM bronze.mobile_app_transactions

--Check the range: min, max, negatives, zeros

SELECT 
MAX(gross_total) AS max_val,
MIN(gross_total) AS min_val,
SUM(CASE WHEN gross_total < 0 THEN 1 ELSE 0 END) AS count_negative_amt,
SUM(CASE WHEN gross_total = 0 THEN 1 ELSE 0 END) AS count_zero_amt
FROM (SELECT 
ISNULL(TRY_CAST(gross_total AS decimal(10,2)),0) AS gross_total
FROM bronze.mobile_app_transactions) AS gross_total
WHERE gross_total IS NOT NULL


--profile the distribution
SELECT
DISTINCT
AVG(gross_total) OVER () AS mean_amt,
PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY gross_total) OVER() AS Q1,
PERCENTILE_CONT(0.50) WITHIN GROUP (ORDER BY gross_total) OVER() AS median_Q2,
PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY gross_total) OVER() AS Q3
FROM (SELECT 
ISNULL(TRY_CAST(gross_total AS decimal(10,2)),0) AS gross_total
FROM bronze.mobile_app_transactions) AS gross_total
WHERE gross_total IS NOT NULL


--flag outliers (IQR method)
WITH convert_gross_total AS(SELECT 
ISNULL(TRY_CAST(gross_total AS decimal(10,2)),0) AS gross_total
FROM bronze.mobile_app_transactions
),

first_third_quartile AS(
SELECT
DISTINCT
PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY gross_total) OVER() AS Q1,
PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY gross_total) OVER() AS Q3
FROM convert_gross_total
WHERE gross_total IS NOT NULL)

SELECT
gross_total,
Q1-1.5*(Q3-Q1) AS first_quart,
Q3+1.5*(Q3-Q1) AS third_quart,
Q1,
Q3
FROM convert_gross_total
CROSS JOIN first_third_quartile
WHERE  gross_total < Q1-1.5*(Q3-Q1)
    OR gross_total > Q3+1.5*(Q3-Q1)


--check consistency with related columns
--qty, price, gross_total, delivery_fee
WITH sales_metrics AS(SELECT
ISNULL(TRY_CAST(qty AS INT),0) AS quantity,
ISNULL(TRY_CAST(price AS decimal(10,2)),0) AS price,
ISNULL(TRY_CAST(gross_total AS decimal(10,2)),0) AS gross_total,
ISNULL(TRY_CAST(delivery_fee AS decimal(10,2)),0) AS delivery_fee
FROM bronze.mobile_app_transactions) 


SELECT
gross_total,
ROUND((quantity*price)+delivery_fee,2) AS expected_total_amt,
ABS(gross_total-ROUND((quantity*price)+delivery_fee,2)) AS variance
FROM sales_metrics
WHERE ABS(gross_total-ROUND((quantity*price)+delivery_fee,2)) > 0.01