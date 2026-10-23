-- Сверка количества позиций и денежных итогов staging и факта.
-- Проверяются число позиций, стоимость товаров и доставки.
-- Учитываются все позиции, без фильтра по статусу заказа.
-- Ожидаемый результат: одна строка; три пары source/fact совпадают.

WITH source_totals AS (
	SELECT
		COUNT(*) AS source_rows,
		SUM(price) AS source_price,
		SUM(freight_value) AS source_freight
	FROM
		staging.order_items
),
	fact_totals AS (
	SELECT 
		COUNT(*) AS fact_rows,
		SUM(price) AS fact_price,
		SUM(freight_value) AS fact_freight
	FROM
		dwh.fact_order_item
)

SELECT
	source_rows,
	fact_rows,
	source_price,
	fact_price,
	source_freight,
	fact_freight
FROM
	source_totals
CROSS JOIN
	fact_totals;
	