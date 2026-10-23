import psycopg
from pathlib import Path
from dotenv import load_dotenv
import os

project_dir = Path(__file__).resolve().parent.parent
load_dotenv(project_dir / ".env")
sql_path = project_dir / "sql" / "18_load_dim_customer.sql"
sql_text = sql_path.read_text(encoding='utf-8')

# Загрузка измерения покупателей в одной транзакции
# При ошибке изменения откатываются.
with psycopg.connect(
    password=os.environ["DB_PASSWORD"]
) as connection:
    with connection.cursor() as cur:
        cur.execute(sql_text)
        processed_rows = cur.rowcount
print(processed_rows)
