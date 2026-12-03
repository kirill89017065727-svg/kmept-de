import sqlite3
import tkinter as tk
from tkinter import messagebox, ttk

from PIL import Image, ImageTk

from shop import RESOURCES, availability, catalog, connect, default_database, rubles

WHITE = "#FFFFFF"
PALE = "#E5F1EA"
GREEN = "#24684D"
LOW_STOCK = "#FFC5AD"
INK = "#162D24"
SECONDARY = "#405A4D"
ASSETS = RESOURCES / "assets"


def label(parent, text, size, *, bold=False, color=INK, **options):
    return tk.Label(parent, text=text, font=("Arial", size, "bold" if bold else "normal"),
                    fg=color, bg=parent.cget("bg"), padx=0, pady=0, anchor="w", **options)


class CatalogWindow:
    def __init__(self, root, db):
        self.root = root
        self.db = db
        self.images = {}
        root.title("Тропа — каталог туристического снаряжения")
        root.iconbitmap(str(ASSETS / "app.ico"))
        root.configure(bg=WHITE)
        root.geometry("1000x760")
        root.minsize(720, 470)

        top = tk.Frame(root, bg=PALE, padx=24, pady=8)
        top.pack(fill="x")
        logo = self.picture(ASSETS / "logo.png", (148, 50))
        tk.Label(top, image=logo, bg=PALE).pack(side="left")
        label(top, "1 июня 2027", 11, color=SECONDARY).pack(side="right")

        heading = tk.Frame(root, bg=WHITE, padx=24, pady=14)
        heading.pack(fill="x")
        label(heading, "Каталог снаряжения", 22, bold=True).pack(side="left")
        refresh = tk.Button(heading, text="Обновить", command=self.refresh, font=("Arial", 11),
                            bg=GREEN, fg=WHITE, activebackground=GREEN, activeforeground=WHITE,
                            padx=14, pady=5, relief="flat", cursor="hand2")
        refresh.pack(side="right")

        viewport = tk.Frame(root, bg=WHITE)
        viewport.pack(fill="both", expand=True, padx=(24, 12), pady=(0, 12))
        self.canvas = tk.Canvas(viewport, bg=WHITE, highlightthickness=0, yscrollincrement=16)
        scroll = ttk.Scrollbar(viewport, orient="vertical", command=self.canvas.yview)
        scroll.pack(side="right", fill="y")
        self.canvas.configure(yscrollcommand=scroll.set)
        self.canvas.pack(side="left", fill="both", expand=True)
        self.cards = tk.Frame(self.canvas, bg=WHITE)
        window = self.canvas.create_window((0, 0), window=self.cards, anchor="nw")
        self.cards.bind("<Configure>", lambda _: self.canvas.configure(scrollregion=self.canvas.bbox("all")))
        self.canvas.bind("<Configure>", lambda event: self.canvas.itemconfigure(window, width=event.width))
        root.bind("<MouseWheel>", lambda event: self.canvas.yview_scroll(-int(event.delta / 120) * 3, "units"))
        root.bind("<Next>", lambda _: self.canvas.yview_scroll(1, "pages"))
        root.bind("<Prior>", lambda _: self.canvas.yview_scroll(-1, "pages"))
        root.bind("<Home>", lambda _: self.canvas.yview_moveto(0))
        root.bind("<End>", lambda _: self.canvas.yview_moveto(1))
        self.refresh()

    def picture(self, path, size):
        if not path.is_file():
            path = ASSETS / "picture.png"
        key = (path, size)
        if key not in self.images:
            with Image.open(path) as source:
                image = source.convert("RGBA")
            image.thumbnail(size, Image.Resampling.LANCZOS)
            self.images[key] = ImageTk.PhotoImage(image, master=self.root)
        return self.images[key]

    def refresh(self):
        try:
            products = catalog(self.db)
            for child in self.cards.winfo_children():
                child.destroy()
            for product in products:
                self.add_card(product)
            if not products:
                label(self.cards, "Каталог пока пуст.", 13).pack(anchor="w")
        except (sqlite3.Error, OSError) as exc:
            messagebox.showerror("Ошибка загрузки каталога", f"Проверьте файлы приложения и повторите обновление.\n{exc}",
                                 parent=self.root)

    def add_card(self, product):
        quantity = product["quantity"]
        background = LOW_STOCK if quantity <= 3 else WHITE
        card = tk.Frame(self.cards, bg=background, highlightthickness=1, highlightbackground="#CDDCD2",
                        padx=12, pady=10)
        card.pack(fill="x", pady=(0, 8), padx=(0, 8))
        card.columnconfigure(1, weight=1)
        path = ASSETS / "Images" / (product["image_name"] or "")
        photo = self.picture(path, (140, 96))
        tk.Label(card, image=photo, bg=background).grid(row=0, column=0, padx=(0, 16))
        details = tk.Frame(card, bg=background)
        details.grid(row=0, column=1, sticky="ew")
        title = label(details, f"{product['manufacturer']} | {product['name']}", 13, bold=True, justify="left")
        title.pack(fill="x")
        label(details, product["category"], 10, color=SECONDARY).pack(fill="x", pady=(3, 0))
        label(details, f"Наличие: {availability(quantity)} · {quantity} шт.", 11).pack(fill="x", pady=(3, 0))
        material = label(details, f"Материал: {product['material']}", 10, color=SECONDARY, justify="left")
        material.pack(fill="x", pady=(3, 0))

        def wrap_details(event):
            title.configure(wraplength=event.width)
            material.configure(wraplength=event.width)

        details.bind("<Configure>", wrap_details)
        price_box = tk.Frame(card, bg=background)
        price_box.grid(row=0, column=2, sticky="e", padx=(12, 0))
        label(price_box, rubles(product["price_kopecks"]), 15, bold=True, color=GREEN).pack(anchor="e")
        if product["discounted"]:
            previous = label(price_box, rubles(product["base_price_kopecks"]), 10, color=SECONDARY)
            previous.configure(font=("Arial", 10, "overstrike"))
            previous.pack(anchor="e")
            label(price_box, "Скидка 25 %", 10, color=GREEN).pack(anchor="e")


def main():
    root = tk.Tk()
    root.withdraw()
    try:
        db = connect(default_database())
    except (OSError, sqlite3.Error, ValueError) as exc:
        messagebox.showerror("Тропа — ошибка базы данных", f"Не удалось открыть каталог.\n{exc}", parent=root)
        root.destroy()
        return
    try:
        CatalogWindow(root, db)
        root.deiconify()
        root.mainloop()
    finally:
        db.close()


if __name__ == "__main__":
    main()
