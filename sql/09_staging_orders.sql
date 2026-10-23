SELECT 
	order_id,
	customer_id,
	order_status,
	order_purchase_timestamp::date AS purchase_date,
	order_delivered_customer_date::date AS delivered_date,
	order_estimated_delivery_date::date AS estimated_delivery_date
FROM 
	raw.orders;

CREATE TABLE IF NOT EXISTS staging.orders
(
	order_id text,
	customer_id text,
	order_status text,
	purchase_date date,
	delivered_date date,
	estimated_delivery_date date
);

BEGIN;

TRUNCATE TABLE staging.orders;

INSERT INTO staging.orders
SELECT 
	order_id,
	customer_id,
	order_status,
	order_purchase_timestamp::date, 
	order_delivered_customer_date::date,
	order_estimated_delivery_date::date
FROM 
	raw.orders;

COMMIT;

SELECT 
	COUNT(*),
	COUNT(DISTINCT order_id)
FROM 
	staging.orders;

SELECT 
	COUNT(order_id)
FROM 
	staging.orders
WHERE 
	order_status='delivered' AND (delivered_date IS NULL OR estimated_delivery_date IS NULL);

SELECT  
	COUNT(order_id)
FROM
	staging.orders
WHERE
	order_status='delivered' AND delivered_date > estimated_delivery_date;

