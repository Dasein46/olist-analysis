INSERT INTO dwh.dim_product
(product_id, product_category_name)
SELECT
	product_id,
	product_category_name
FROM
	staging.products
ON CONFLICT (product_id)
DO UPDATE SET
	product_category_name=EXCLUDED.product_category_name;