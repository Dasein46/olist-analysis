-- Измерение товаров: одна строка — один товар.
-- product_id — идентификатор источника; product_key — внутренний ключ DWH.

CREATE TABLE IF NOT EXISTS dwh.dim_product
(product_key integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
product_id text NOT NULL UNIQUE,
product_category_name text);

-- Проверка уникальности товаров: total_rows = unique_products.

SELECT 
	COUNT(*) AS total_rows,
	COUNT(DISTINCT product_id) AS unique_products
FROM 
	dwh.dim_product;

-- Пример соответствия product_id и product_key.

SELECT 
	product_id,
	product_key
FROM
	dwh.dim_product
ORDER BY 
	product_id
LIMIT 3;