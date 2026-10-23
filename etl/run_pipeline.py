# Обновляем DWH из подготовленного staging и проверяем витрину.
# Все шаги запускаются тем же Python, что и этот runner.
# check=True прерывает цепочку при ошибке шага.
# Каждый загрузчик управляет своей транзакцией.
from pathlib import Path
import subprocess
import sys

# Находим корень проекта независимо от текущей папки запуска.
project_dir = Path(__file__).resolve().parent.parent
# 1. Проверяем наличие заказов для всех товарных позиций staging.
subprocess.run(
    [sys.executable, str(project_dir / "etl" / "check_data_quality.py")],
    check=True
)
# 2. Обновляем измерение товаров перед загрузкой факта.
subprocess.run(
    [sys.executable, str(project_dir / "etl" / "load_dim_product.py")],
    check=True
)
# 3. Обновляем измерение покупателей перед загрузкой факта.
subprocess.run(
    [sys.executable, str(project_dir / "etl" / "load_dim_customer.py")],
    check=True
)
# 4. Перезагружаем факт и сверяем число позиций и денежные итоги.
subprocess.run(
    [sys.executable, str(project_dir / "etl" / "load_fact_order_item.py")],
    check=True
)
# 5. Сверяем число заказов, позиций и суммы витрины с фактом.
subprocess.run(
    [sys.executable, str(project_dir / "etl" / "check_order_summary.py")],
    check=True
)

print("Загрузка DWH и проверка витрины завершены.")
