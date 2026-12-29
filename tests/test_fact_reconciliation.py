"""Regression checks for the reconciliation SQL on an isolated SQLite fixture.

SQLite >= 3.39 supports FULL OUTER JOIN and IS DISTINCT FROM.
This fixture checks comparison semantics; it does not replace execution on PostgreSQL.
"""
import sqlite3
import unittest
from pathlib import Path


@unittest.skipIf(sqlite3.sqlite_version_info < (3, 39, 0), "SQLite >= 3.39 required")
class FactReconciliationTests(unittest.TestCase):
    def setUp(self):
        self.db = sqlite3.connect(":memory:")
        self.addCleanup(self.db.close)
        self.sql = (Path(__file__).resolve().parents[1] / "sql" / "22_check_fact_order_item.sql").read_text(
            encoding="utf-8"
        )
        self.db.executescript("""
            ATTACH DATABASE ':memory:' AS staging;
            ATTACH DATABASE ':memory:' AS dwh;
            CREATE TABLE staging.order_items(order_id TEXT, order_item_id INT, product_id TEXT, price NUMERIC, freight_value NUMERIC);
            CREATE TABLE staging.orders(order_id TEXT, customer_id TEXT, purchase_date TEXT);
            CREATE TABLE dwh.dim_product(product_id TEXT, product_key INTEGER);
            CREATE TABLE dwh.dim_customer(customer_id TEXT, customer_key INTEGER);
            CREATE TABLE dwh.fact_order_item(order_id TEXT, order_item_id INT, product_key INT, customer_key INT, purchase_date TEXT, price NUMERIC, freight_value NUMERIC);
            INSERT INTO staging.order_items VALUES ('o1',1,'p1',20,3),('o1',2,'p2',30,4),('o2',1,'p2',50,5);
            INSERT INTO staging.orders VALUES ('o1','c1','2018-01-01'),('o2','c2','2018-01-02');
            INSERT INTO dwh.dim_product VALUES ('p1',11),('p2',12);
            INSERT INTO dwh.dim_customer VALUES ('c1',21),('c2',22);
            INSERT INTO dwh.fact_order_item VALUES ('o1',1,11,21,'2018-01-01',20,3),('o1',2,12,21,'2018-01-01',30,4),('o2',1,12,22,'2018-01-02',50,5);
        """)

    def assert_reconciliation(self, expected):
        totals = self.db.execute(self.sql).fetchone()
        self.assertEqual(totals, (3, 3, 100, 100, 12, 12, expected))

    def test_exact_match(self):
        self.assert_reconciliation(0)

    def test_swapped_product_keys(self):
        self.db.execute("UPDATE dwh.fact_order_item SET product_key=CASE product_key WHEN 11 THEN 12 WHEN 12 THEN 11 END WHERE order_id='o1'")
        self.assert_reconciliation(2)

    def test_wrong_customer_key(self):
        self.db.execute("UPDATE dwh.fact_order_item SET customer_key=99 WHERE order_id='o2'")
        self.assert_reconciliation(1)

    def test_swapped_amounts(self):
        self.db.execute("UPDATE dwh.fact_order_item SET price=CASE order_item_id WHEN 1 THEN 30 WHEN 2 THEN 20 END WHERE order_id='o1'")
        self.assert_reconciliation(2)

    def test_missing_and_extra_positions(self):
        self.db.execute("UPDATE dwh.fact_order_item SET order_id='extra' WHERE order_id='o2'")
        self.assert_reconciliation(2)


if __name__ == "__main__":
    unittest.main()
