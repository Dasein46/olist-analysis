-- Заполняем таблицу фактов товарными позициями заказов.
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