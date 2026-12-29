import psycopg
from pathlib import Path
from dotenv import load_dotenv
import os

project_dir = Path(__file__).resolve().parent.parent
load_dotenv(project_dir / ".env")
sql_path = project_dir / "sql" / "21_load_fact_order_item.sql"
sql_text = sql_path.read_text(encoding='utf-8')
check_sql_path = project_dir / "sql" / "22_check_fact_order_item.sql"
check_sql_text = check_sql_path.read_text(encoding='utf-8')

# Полная перезагрузка таблицы фактов.
# При ошибке изменения откатываются.
with psycopg.connect(
    password=os.environ["DB_PASSWORD"]
) as connection:
    with connection.cursor() as cur:
        cur.execute("TRUNCATE TABLE dwh.fact_order_item;")
        cur.execute(sql_text)
        processed_rows = cur.rowcount
        cur.execute(check_sql_text)
        totals = cur.fetchone()
        (
            source_rows,
            fact_rows,
            source_price,
            fact_price,
            source_freight,
            fact_freight,
            mismatched_rows
        ) = totals
        if source_rows != fact_rows:
            raise ValueError("Количество позиций не совпадает")
        if source_price != fact_price:
            raise ValueError("Итоговая выручка от продаж не совпадает")
        if source_freight != fact_freight:
            raise ValueError("Стоимость доставки не совпадает")
        if mismatched_rows != 0:
            raise ValueError(f"Позиции с расхождениями по ключам или полям: {mismatched_rows}")
print(processed_rows)
print(f"source_rows={source_rows}, fact_rows={fact_rows}")
print(f"source_price={source_price}, fact_price={fact_price}")
print(f"source_freight={source_freight}, fact_freight={fact_freight}")
print(f"mismatched_rows={mismatched_rows}")
