-- Витрина итогов по заказам на основе DWH.
-- Одна строка — один заказ (order_id).
-- Показатели: число позиций, стоимость товаров и доставки.
-- Учитываются все позиции, без фильтра по статусу заказа.

CREATE OR REPLACE VIEW mart.order_summary AS
SELECT 
    order_id,
	COUNT(order_item_id) AS amount_items_order,
	SUM(price) AS total_price_order,
	SUM(freight_value) AS total_freight_order
FROM
	dwh.fact_order_item
GROUP BY
	order_id;

-- Просмотр первых пяти заказов для проверки структуры результата.

SELECT *
FROM mart.order_summary
ORDER BY order_id
LIMIT 5;