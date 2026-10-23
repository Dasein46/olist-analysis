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