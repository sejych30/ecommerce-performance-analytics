"""Regression test for the join-grain fix, delivery dates and missing values."""
import sqlite3
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class OrderModelTest(unittest.TestCase):
    def test_multiple_items_payments_and_reviews(self):
        db = sqlite3.connect(":memory:")
        self.addCleanup(db.close)
        db.executescript("""
            CREATE TABLE orders (order_id TEXT, customer_id TEXT, order_status TEXT,
                order_purchase_timestamp TEXT, order_delivered_customer_date TEXT,
                order_estimated_delivery_date TEXT);
            CREATE TABLE customers (customer_id TEXT, customer_state TEXT);
            CREATE TABLE payments (order_id TEXT, payment_value REAL);
            CREATE TABLE order_items (order_id TEXT, price REAL, freight_value REAL);
            CREATE TABLE reviews (order_id TEXT, review_score REAL);
            INSERT INTO customers VALUES ('c','SP');
            INSERT INTO orders VALUES
              ('a','c','delivered','2024-01-01','2024-01-03 18:00:00','2024-01-03'),
              ('b','c','delivered','2024-01-01','2024-01-04','2024-01-03'),
              ('c','c','delivered','2024-01-01',NULL,'2024-01-03');
            INSERT INTO payments VALUES ('a',30),('a',70),('b',50);
            INSERT INTO order_items VALUES ('a',40,5),('a',50,5),('b',40,10);
            INSERT INTO reviews VALUES ('a',4),('a',5),('b',2);
        """)
        db.executescript((ROOT / "sql/05_order_level_model.sql").read_text())
        rows = db.execute(
            "SELECT order_id, paid_brl, item_value_brl, freight_brl, review_score, late_delivery "
            "FROM order_fact ORDER BY order_id"
        ).fetchall()
        self.assertEqual(rows, [
            ('a', 100.0, 90.0, 10.0, 4.5, 0),
            ('b', 50.0, 40.0, 10.0, 2.0, 1),
            ('c', None, None, None, None, None),
        ])


if __name__ == "__main__":
    unittest.main()
