import psycopg
from pathlib import Path
from dotenv import load_dotenv
import os

# Определяем путь к настройкам
project_dir = Path(__file__).resolve().parent.parent
load_dotenv(project_dir / ".env")

# Проверяем подключение: имя базы и пользователя.
with psycopg.connect(
    password=os.environ["DB_PASSWORD"]
) as connection:
    with connection.cursor() as cur:
        cur.execute("""SELECT current_database(), current_user;""")
        result = cur.fetchone()
print(result)
