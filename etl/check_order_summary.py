# Проверяем итоги витрины заказов по данным таблицы фактов.
# При расхождении завершаем скрипт с ошибкой.
import psycopg
from pathlib import Path
from dotenv import load_dotenv
import os

project_dir = Path(__file__).resolve().parent.parent
load_dotenv(project_dir / ".env")
sql_path = project_dir / "sql" / "23_check_order_summary.sql"
sql_text = sql_path.read_text(encoding='utf-8')

# Проверяем, что значения в витрине совпадают с фактом.
# При нарушении проверка завершится с ошибкой.
with psycopg.connect(
    password=os.environ["DB_PASSWORD"]
) as connection:
    with connection.cursor() as cur:
        cur.execute(sql_text)
        totals = cur.fetchone()
        (fact_orders,
         mart_orders,
         fact_items,
         mart_items,
         fact_price,
         mart_price,
         fact_freight,
         mart_freight) = totals
        if fact_orders != mart_orders:
            raise ValueError(
                "Количество заказов в витрине не совпадает с фактом"
            )
        if fact_items != mart_items:
            raise ValueError(
                "Количество товаров в витрине не совпадает с фактом"
            )
        if fact_price != mart_price:
            raise ValueError(
                "Стоимость товаров в витрине не совпадает с фактом"
            )
        if fact_freight != mart_freight:
            raise ValueError(
                "Стоимость доставки в витрине не совпадает с фактом"
            )
print(f"fact_orders({fact_orders}) = mart_orders({mart_orders})")
print(f"fact_items({fact_items}) = mart_items({mart_items})")
print(f"fact_price({fact_price}) = mart_price({mart_price})")
print(f"fact_freight({fact_freight}) = mart_freight({mart_freight})")
print("Проверка витрины заказов пройдена.")
