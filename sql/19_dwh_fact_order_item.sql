-- Таблица фактов: одна строка — одна товарная позиция заказа.
-- Зерно определяется парой (order_id, order_item_id).

CREATE TABLE IF NOT EXISTS dwh.fact_order_item
(order_id text,
order_item_id integer,
PRIMARY KEY (order_id, order_item_id),
product_key integer NOT NULL REFERENCES dwh.dim_product (product_key),
customer_key integer NOT NULL REFERENCES dwh.dim_customer (customer_key),
purchase_date date,
price numeric(10, 2),
freight_value numeric(10, 2));

-- Полная перезагрузка таблицы фактов из staging в одной транзакции.

BEGIN;

TRUNCATE TABLE dwh.fact_order_item;

INSERT INTO dwh.fact_order_item
	(order_id,
	order_item_id,
	product_key,
	customer_key,
	purchase_date,
	price,
	freight_value)
SELECT 
	order_id,
	order_item_id,
	product_key,
	customer_key,
	purchase_date,
	price,
	freight_value
FROM
	staging.order_items
LEFT JOIN
	staging.orders
USING
	(order_id)
LEFT JOIN
	dwh.dim_product
USING
	(product_id)
LEFT JOIN
	dwh.dim_customer
USING
	(customer_id);

COMMIT;

-- Проверка зерна факта и заполненности ключей измерений.

SELECT
	COUNT(*) AS total_rows,
	COUNT(DISTINCT(order_id, order_item_id)) AS unique_pairs,
	COUNT(*) FILTER (WHERE product_key IS NULL) AS empty_product_keys,
	COUNT(*) FILTER (WHERE customer_key IS NULL) AS empty_customer_keys
FROM 
	dwh.fact_order_item;

-- total_rows = unique_pairs; empty_product_keys = empty_customer_keys = 0.

-- Денежные итоги источника для сверки с таблицей фактов.
-- Учитываются все товарные позиции, без фильтра по статусу заказа.

SELECT
	SUM(price) AS total_price,
	SUM(freight_value) AS total_freight_value
FROM
	staging.order_items;

-- Проверка сохранения денежных итогов при загрузке факта.
-- Обе суммы должны совпадать с соответствующими суммами staging.

SELECT
	SUM(price) AS total_price,
	SUM(freight_value) AS total_freight_value
FROM
	dwh.fact_order_item;

-- Проверка сохранения общей суммы после соединения с категориями.
-- Итог должен совпадать с SUM(price) из таблицы фактов.

SELECT 
	SUM(total_price) AS total_price
FROM
(SELECT 
	product_category_name,
	SUM(price) AS total_price
FROM 
	dwh.fact_order_item
LEFT JOIN
	dwh.dim_product
USING
	(product_key)
GROUP BY 
	product_category_name) category_sales;