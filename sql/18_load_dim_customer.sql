INSERT INTO dwh.dim_customer
(customer_id,
customer_unique_id,
customer_city,
customer_state)
SELECT 
	customer_id,
	customer_unique_id,
	customer_city,
	customer_state
FROM
	staging.customers
ON CONFLICT (customer_id)
DO UPDATE SET
	customer_unique_id = EXCLUDED.customer_unique_id,
	customer_city = EXCLUDED.customer_city,
	customer_state = EXCLUDED.customer_state;
