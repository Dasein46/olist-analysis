CREATE TABLE IF NOT EXISTS staging.reviews
(
	LIKE raw.order_reviews
);

BEGIN;

TRUNCATE TABLE staging.reviews;

INSERT INTO staging.reviews
SELECT *
FROM raw.order_reviews;

COMMIT;

SELECT
	COUNT(*) AS total_rows
FROM
	raw.order_reviews;

SELECT
	COUNT(*) AS total_rows
FROM
	staging.reviews;

SELECT
	COUNT(*) AS total_rows
FROM
	staging.reviews
WHERE
	review_score < 1 OR review_score > 5 OR review_score IS NULL;

SELECT 
	COUNT(*) AS amount_orders
FROM staging.reviews
LEFT JOIN staging.orders
USING(order_id)
WHERE staging.orders.order_id IS NULL;