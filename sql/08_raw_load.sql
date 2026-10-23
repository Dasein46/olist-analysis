CREATE TABLE IF NOT EXISTS raw.orders
(
	LIKE public.orders
);

CREATE TABLE IF NOT EXISTS raw.order_items
(
	LIKE public.order_items
);

CREATE TABLE IF NOT EXISTS raw.customers
(
	LIKE public.customers
);

CREATE TABLE IF NOT EXISTS raw.products
(
	LIKE public.products
);

CREATE TABLE IF NOT EXISTS raw.order_reviews
(
	LIKE public.order_reviews
);

BEGIN;
TRUNCATE TABLE raw.orders;

TRUNCATE TABLE raw.order_items;

TRUNCATE TABLE raw.customers;

TRUNCATE TABLE raw.products;

TRUNCATE TABLE raw.order_reviews;

INSERT INTO raw.orders
SELECT *
FROM public.orders;

INSERT INTO raw.order_items
SELECT *
FROM public.order_items;

INSERT INTO raw.customers
SELECT *
FROM public.customers;

INSERT INTO raw.products
SELECT *
FROM public.products;

INSERT INTO raw.order_reviews
SELECT *
FROM public.order_reviews;
COMMIT;

SELECT COUNT(*), COUNT(DISTINCT order_id)
FROM raw.orders;

SELECT COUNT(*)
FROM raw.order_items;

SELECT order_id, order_item_id
FROM raw.order_items
GROUP BY order_id, order_item_id
HAVING COUNT(*) > 1;

SELECT COUNT(*)
FROM raw.customers;

SELECT COUNT(*)
FROM raw.products;

SELECT COUNT(*)
FROM raw.order_reviews;