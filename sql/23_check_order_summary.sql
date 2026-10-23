-- Сверка числа заказов, позиций и денежных итогов витрины с фактом.
-- Ожидаемый результат: одна строка; четыре пары значений совпадают.

WITH fact_totals AS (
	SELECT
		COUNT(DISTINCT order_id) AS fact_orders,
		COUNT(*) AS fact_items,
		SUM(price) AS fact_price,
		SUM(freight_value) AS fact_freight
	FROM
		dwh.fact_order_item
),
	mart_totals AS (
	SELECT 
		COUNT(*) AS mart_orders,
		SUM(amount_items_order) AS mart_items,
		SUM(total_price_order) AS mart_price,
		SUM(total_freight_order) AS mart_freight
	FROM
		mart.order_summary
)

SELECT
	fact_orders,
	mart_orders,
	fact_items,
	mart_items,
	fact_price,
	mart_price,
	fact_freight,
	mart_freight
FROM
	fact_totals
CROSS JOIN
	mart_totals;
	