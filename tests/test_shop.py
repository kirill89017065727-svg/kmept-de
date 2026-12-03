import sqlite3
import tempfile
import unittest
from pathlib import Path

from shop import availability, catalog, connect, place_order, rubles


class ShopTests(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.path = Path(temp.name) / "shop.db"
        self.db = connect(self.path)
        self.addCleanup(self.db.close)

    def test_import_and_reopen(self):
        second = connect(self.path)
        try:
            for table, count in {"product": 31, "variant": 35, "stock_item": 92, "app_user": 20,
                                 "sales_order": 10, "order_line": 30}.items():
                self.assertEqual(second.execute(f"SELECT count(*) FROM {table}").fetchone()[0], count)
            self.assertEqual(second.execute("PRAGMA foreign_key_check").fetchall(), [])
            self.assertEqual(second.execute("PRAGMA integrity_check").fetchone()[0], "ok")
        finally:
            second.close()

    def test_sale_month_and_rounding(self):
        self.db.execute("DELETE FROM sales_order")
        self.db.execute("UPDATE product SET base_price_kopecks = 10002 WHERE sku = 'TR-001'")
        item = self.db.execute("SELECT id FROM stock_item WHERE sku = 'TR-001'").fetchone()[0]
        self.db.execute("INSERT INTO sales_order VALUES (1, '2027-04-30', 1)")
        self.db.execute("INSERT INTO order_line VALUES (1, ?, 1, 9000)", (item,))
        for day, expected in [("2027-04-30", 7502), ("2027-05-01", 10002),
                              ("2027-05-31", 10002), ("2027-06-01", 7502)]:
            with self.subTest(day=day):
                self.db.execute("UPDATE sales_order SET ordered_on = ?", (day,))
                self.assertEqual(catalog(self.db)[0]["price_kopecks"], expected)

    def test_stock_totals_and_display(self):
        self.assertEqual([availability(q) for q in (0, 3, 5, 6)], ["мало", "мало", "мало", "много"])
        for row in catalog(self.db):
            total = self.db.execute("SELECT SUM(available) FROM stock_item WHERE sku = ?", (row["sku"],)).fetchone()[0]
            self.assertEqual(row["quantity"], total)
        self.assertEqual(rubles(123456), "1 234,56 ₽")

    def test_order_and_failed_confirmation(self):
        stock = self.db.execute("SELECT * FROM stock_item WHERE available >= 2 ORDER BY id LIMIT 2").fetchall()
        first, second = stock
        prices = {p["sku"]: p["price_kopecks"] for p in catalog(self.db)}
        login = self.db.execute("SELECT login FROM app_user WHERE id = 1").fetchone()[0]
        order_id = place_order(self.db, login, {first["id"]: 1, second["id"]: 2})
        header = self.db.execute("SELECT ordered_on, customer_id FROM sales_order WHERE id = ?", (order_id,)).fetchone()
        self.assertEqual(tuple(header), ("2027-06-01", 1))
        lines = self.db.execute("SELECT * FROM order_line WHERE order_id = ? ORDER BY stock_item_id", (order_id,)).fetchall()
        self.assertEqual([(r["quantity"], r["unit_price_kopecks"]) for r in lines],
                         [(1, prices[first["sku"]]), (2, prices[second["sku"]])])
        for cart in ({first["id"]: 1, second["id"]: 999}, {}, {first["id"]: 0}, {first["id"]: 1.5}):
            with self.assertRaises(ValueError):
                place_order(self.db, login, cart)
        with self.assertRaises(ValueError):
            place_order(self.db, "unknown-user", {first["id"]: 1})
        for item, taken in [(first, 1), (second, 2)]:
            left = self.db.execute("SELECT available FROM stock_item WHERE id = ?", (item["id"],)).fetchone()[0]
            self.assertEqual(left, item["available"] - taken)
        self.assertEqual(self.db.execute("SELECT count(*) FROM sales_order").fetchone()[0], 11)

    def test_database_constraints(self):
        for sql in [
            "UPDATE stock_item SET available = -1 WHERE id = 1",
            "UPDATE order_line SET quantity = 0",
            "UPDATE order_line SET quantity = 1.5",
            "INSERT INTO stock_item SELECT 999, sku, variant_id, 0 FROM stock_item WHERE id = 1",
            "UPDATE app_user SET login = (SELECT login FROM app_user WHERE id = 1) WHERE id = 2",
            "UPDATE sales_order SET customer_id = -1",
            "INSERT INTO product SELECT * FROM product LIMIT 1",
        ]:
            with self.subTest(sql=sql), self.assertRaises(sqlite3.IntegrityError):
                self.db.execute(sql)
