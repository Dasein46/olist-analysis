-- Сверка количества позиций и денежных итогов staging и факта.
-- Проверяются число позиций, стоимость товаров и доставки.
-- Учитываются все позиции, без фильтра по статусу заказа.
-- Дополнительно проверяется соответствие каждой позиции источнику по зерну факта,
-- ключам измерений, дате и суммам.
-- Ожидаемый результат: одна строка; три пары source/fact совпадают,
-- mismatched_rows = 0.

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
),
expected_items AS (
	SELECT
		oi.order_id,
		oi.order_item_id,
		dp.product_key,
		dc.customer_key,
		o.purchase_date,
		oi.price,
		oi.freight_value
	FROM staging.order_items AS oi
	LEFT JOIN staging.orders AS o USING (order_id)
	LEFT JOIN dwh.dim_product AS dp USING (product_id)
	LEFT JOIN dwh.dim_customer AS dc USING (customer_id)
),
row_check AS (
	SELECT COUNT(*) AS mismatched_rows
	FROM expected_items AS e
	FULL OUTER JOIN dwh.fact_order_item AS f
		ON e.order_id = f.order_id AND e.order_item_id = f.order_item_id
	WHERE e.order_id IS NULL OR f.order_id IS NULL
		OR e.product_key IS NULL OR e.customer_key IS NULL
		OR e.product_key IS DISTINCT FROM f.product_key
		OR e.customer_key IS DISTINCT FROM f.customer_key
		OR e.purchase_date IS DISTINCT FROM f.purchase_date
		OR e.price IS DISTINCT FROM f.price
		OR e.freight_value IS DISTINCT FROM f.freight_value
)

SELECT
	source_rows,
	fact_rows,
	source_price,
	fact_price,
	source_freight,
	fact_freight,
	mismatched_rows
FROM
	source_totals
CROSS JOIN
	fact_totals
CROSS JOIN
	row_check;
	