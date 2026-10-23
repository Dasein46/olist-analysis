-- Одна строка — одна товарная позиция заказа.
-- Зерно определяется парой (order_id, order_item_id).
-- Подготовка товарных позиций: raw.order_items → staging.order_items.

CREATE TABLE IF NOT EXISTS staging.order_items
	(order_id text,
	order_item_id integer,
	product_id text, 
	seller_id text,
	shipping_limit_date timestamp,
	price numeric(10,2),
	freight_value numeric(10,2));

-- Полная перезагрузка staging.order_items в одной транзакции.

BEGIN;

TRUNCATE TABLE staging.order_items;

INSERT INTO staging.order_items
	(order_id,
	order_item_id,
	product_id,
	seller_id,
	shipping_limit_date,
	price,
	freight_value)
SELECT
	order_id,
	order_item_id,
	product_id,
	seller_id,
	shipping_limit_date,
	price,
	freight_value
FROM 
	raw.order_items;

COMMIT;

-- Проверка уникальности товарных позиций заказа.

SELECT
	COUNT(*) AS total_rows,
	COUNT(DISTINCT (order_id, order_item_id)) AS unique_items
FROM
	staging.order_items;

-- Проверка отрицательных значений цены и стоимости доставки.

SELECT
	COUNT(*) AS negative_amount_rows
FROM
	staging.order_items
WHERE
	price < 0 OR freight_value < 0;

-- Проверка пропусков в идентификаторах и денежных полях.

SELECT 
	COUNT(*) AS negative_amount_rows
FROM 
	staging.order_items
WHERE 
	order_id IS NULL
	OR
	order_item_id IS NULL
	OR
	product_id IS NULL
	OR
	price IS NULL
	OR
	freight_value IS NULL;

-- Проверка товарных позиций без соответствующего заказа.
-- Ожидаемый результат: 0.
SELECT 
	COUNT(*) AS orphan_item_rows
FROM 
	staging.order_items AS oi
WHERE NOT EXISTS (
    SELECT 1
    FROM staging.orders AS o
    WHERE o.order_id = oi.order_id
);