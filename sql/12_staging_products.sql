CREATE TABLE IF NOT EXISTS staging.products
(
	LIKE raw.products
);

BEGIN;

TRUNCATE TABLE staging.products;

INSERT INTO staging.products
SELECT *
FROM raw.products;

COMMIT;

SELECT
	COUNT(*) AS total_rows,
	COUNT(DISTINCT product_id) AS unique_products
FROM
	staging.products;

SELECT
	COUNT(*) AS total_rows
FROM
	raw.products;

SELECT 
	COUNT(product_id) AS amount_products
FROM
	staging.order_items
LEFT JOIN staging.products
USING(product_id)
WHERE
	staging.products.product_id IS NULL;