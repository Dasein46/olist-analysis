-- Измерение покупателей: одна строка — одна исходная запись customer_id.
-- customer_key — внутренний ключ DWH.

CREATE TABLE IF NOT EXISTS dwh.dim_customer
(customer_key integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
customer_id text NOT NULL UNIQUE,
customer_unique_id text,
customer_city text,
customer_state text);

-- Проверка уникальности записей покупателей: total_rows = unique_customer_ids.

SELECT
	COUNT(*) AS total_rows,
	COUNT(DISTINCT customer_id) AS unique_customer_ids
FROM
	dwh.dim_customer;




