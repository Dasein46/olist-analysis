import psycopg
from pathlib import Path
from dotenv import load_dotenv
import os

project_dir = Path(__file__).resolve().parent.parent
load_dotenv(project_dir / ".env")
sql_path = project_dir / "sql" / "20_check_data_quality.sql"
sql_text = sql_path.read_text(encoding='utf-8')

# Проверяем, что у каждой товарной позиции есть заказ.
# При нарушении проверка завершится с ошибкой.
with psycopg.connect(
    password=os.environ["DB_PASSWORD"]
) as connection:
    with connection.cursor() as cur:
        cur.execute(sql_text)
        result = cur.fetchone()[0]
if result != 0:
    raise ValueError("Обнаружены товарные позиции без заказа")
print("Проверка пройдена: товарных позиций без заказа — 0.")
