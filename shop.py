import os
import sqlite3
from datetime import date, timedelta
from pathlib import Path

RESOURCES = Path(__file__).resolve().parent
TRAINING_DATE = date(2027, 6, 1)


def default_database():
    home = Path(os.environ.get("LOCALAPPDATA") or Path.home())
    return home / "Tropa" / "catalog.sqlite3"


def connect(path):
    path = Path(path)
    path.parent.mkdir(parents=True, exist_ok=True)
    db = sqlite3.connect(path, timeout=10)
    db.row_factory = sqlite3.Row
    try:
        db.execute("PRAGMA foreign_keys = ON")
        # Одновременный первый запуск должен импортировать справочники ровно один раз.
        with db:
            db.execute("BEGIN IMMEDIATE")
            version = db.execute("PRAGMA user_version").fetchone()[0]
            if version == 0:
                script = (RESOURCES / "database" / "tropa.sql").read_text(encoding="utf-8")
                statement = ""
                for line in script.splitlines(keepends=True):
                    statement += line
                    if sqlite3.complete_statement(statement):
                        db.execute(statement)
                        statement = ""
            elif version != 1:
                raise ValueError("Версия базы данных не поддерживается.")
        return db
    except Exception:
        db.close()
        raise


def catalog(db):
    month_end = TRAINING_DATE.replace(day=1)
    month_start = (month_end - timedelta(days=1)).replace(day=1)
    return db.execute("""
        WITH sold AS (
            SELECT DISTINCT s.sku
            FROM sales_order o
            JOIN order_line l ON l.order_id = o.id
            JOIN stock_item s ON s.id = l.stock_item_id
            WHERE o.ordered_on >= ? AND o.ordered_on < ?
        ), inventory AS (
            SELECT sku, SUM(available) AS quantity
            FROM stock_item GROUP BY sku
        )
        SELECT p.*, c.name AS category, COALESCE(i.quantity, 0) AS quantity,
               CASE WHEN sold.sku IS NULL THEN (p.base_price_kopecks * 3 + 2) / 4
                    ELSE p.base_price_kopecks END AS price_kopecks,
               sold.sku IS NULL AS discounted
        FROM product p
        JOIN subcategory sc ON sc.id = p.subcategory_id
        JOIN category c ON c.id = sc.category_id
        LEFT JOIN inventory i ON i.sku = p.sku
        LEFT JOIN sold ON sold.sku = p.sku
        ORDER BY p.sku
    """, (month_start.isoformat(), month_end.isoformat())).fetchall()


def place_order(db, login, quantities):
    """Подтвердить корзину {id товарной позиции: количество} на имя клиента."""
    if not quantities:
        raise ValueError("Добавьте хотя бы одну позицию в заказ.")
    if any(type(q) is not int or q < 1 for q in quantities.values()):
        raise ValueError("Количество должно быть положительным целым числом.")

    with db:
        db.execute("BEGIN IMMEDIATE")
        user = db.execute("SELECT id FROM app_user WHERE login = ?", (login,)).fetchone()
        if user is None:
            raise ValueError("Логин отсутствует в списке пользователей.")
        prices = {p["sku"]: p["price_kopecks"] for p in catalog(db)}
        order_id = db.execute(
            "INSERT INTO sales_order (ordered_on, customer_id) VALUES (?, ?)",
            (TRAINING_DATE.isoformat(), user["id"]),
        ).lastrowid
        for item_id, quantity in quantities.items():
            item = db.execute("SELECT sku, available FROM stock_item WHERE id = ?", (item_id,)).fetchone()
            if item is None:
                raise ValueError("Исполнение отсутствует в каталоге.")
            if quantity > item["available"]:
                raise ValueError(f"Недостаточно товара {item['sku']}. Доступно {item['available']} шт.")
            db.execute("UPDATE stock_item SET available = available - ? WHERE id = ?", (quantity, item_id))
            db.execute(
                "INSERT INTO order_line (order_id, stock_item_id, quantity, unit_price_kopecks) VALUES (?, ?, ?, ?)",
                (order_id, item_id, quantity, prices[item["sku"]]),
            )
    return order_id


def availability(quantity):
    return "много" if quantity > 5 else "мало"


def rubles(kopecks):
    whole, fraction = divmod(kopecks, 100)
    grouped = f"{whole:,}".replace(",", " ")
    return f"{grouped},{fraction:02d} ₽"
