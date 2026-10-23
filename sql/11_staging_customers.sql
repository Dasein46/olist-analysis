CREATE TABLE IF NOT EXISTS staging.customers
(
	customer_id text,
	customer_unique_id text,
	customer_zip_code_prefix text,
	customer_city text,
	customer_state text
);

BEGIN;

TRUNCATE staging.customers;

INSERT INTO staging.customers 
SELECT 
	customer_id,
	customer_unique_id,
	customer_zip_code_prefix,
	customer_city,
	customer_state
FROM
	raw.customers;

COMMIT;

SELECT 
	COUNT(*) AS total_rows,
	COUNT(DISTINCT customer_id) AS unique_customers
FROM
	staging.customers;


SELECT 
	COUNT(*) AS total_rows
FROM
	staging.orders
LEFT JOIN staging.customers
USING(customer_id)
WHERE
	staging.customers.customer_id IS NULL;