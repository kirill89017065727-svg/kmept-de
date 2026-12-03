PRAGMA foreign_keys = ON;

CREATE TABLE category (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL UNIQUE
) STRICT;

CREATE TABLE subcategory (
    id INTEGER PRIMARY KEY,
    category_id INTEGER NOT NULL REFERENCES category(id) ON DELETE RESTRICT,
    name TEXT NOT NULL,
    UNIQUE (category_id, name)
) STRICT;

CREATE TABLE product (
    sku TEXT PRIMARY KEY,
    subcategory_id INTEGER NOT NULL REFERENCES subcategory(id) ON DELETE RESTRICT,
    name TEXT NOT NULL,
    manufacturer TEXT NOT NULL,
    material TEXT NOT NULL,
    description TEXT NOT NULL,
    image_name TEXT,
    base_price_kopecks INTEGER NOT NULL CHECK (base_price_kopecks >= 0)
) STRICT;

CREATE TABLE variant (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL UNIQUE
) STRICT;

CREATE TABLE stock_item (
    id INTEGER PRIMARY KEY,
    sku TEXT NOT NULL REFERENCES product(sku) ON DELETE RESTRICT,
    variant_id INTEGER NOT NULL REFERENCES variant(id) ON DELETE RESTRICT,
    available INTEGER NOT NULL CHECK (available >= 0),
    UNIQUE (sku, variant_id)
) STRICT;

CREATE TABLE app_user (
    id INTEGER PRIMARY KEY,
    login TEXT COLLATE NOCASE NOT NULL UNIQUE,
    surname TEXT NOT NULL,
    given_name TEXT NOT NULL,
    patronymic TEXT NOT NULL,
    role TEXT NOT NULL CHECK (role IN ('Авторизованный пользователь', 'Менеджер', 'Администратор'))
) STRICT;

CREATE TABLE sales_order (
    id INTEGER PRIMARY KEY,
    ordered_on TEXT NOT NULL CHECK (date(ordered_on, '+0 days') IS ordered_on),
    customer_id INTEGER NOT NULL REFERENCES app_user(id) ON DELETE RESTRICT
) STRICT;

CREATE TABLE order_line (
    order_id INTEGER NOT NULL REFERENCES sales_order(id) ON DELETE CASCADE,
    stock_item_id INTEGER NOT NULL REFERENCES stock_item(id) ON DELETE RESTRICT,
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    unit_price_kopecks INTEGER NOT NULL CHECK (unit_price_kopecks >= 0),
    PRIMARY KEY (order_id, stock_item_id)
) STRICT;

CREATE INDEX sales_order_date ON sales_order(ordered_on);
CREATE INDEX order_line_stock ON order_line(stock_item_id);


-- Исходные данные магазина на 1 июня 2027 года.
INSERT INTO category VALUES (NULL, 'Рюкзаки');
INSERT INTO subcategory VALUES (NULL, 1, 'Однодневные рюкзаки');
INSERT INTO product VALUES ('TR-001', 1, 'Рюкзак «Мох»', 'Лесная артель', 'Полиэстер 420D, сетчатая подкладка', 'Компактный рюкзак с округлой молнией и мягкими лямками для коротких выходов.', 'TR-001.png', 349000);
INSERT INTO product VALUES ('TR-002', 1, 'Рюкзак «Быстрина»', 'Речной берег', 'Нейлон 210D рипстоп, эластичный шнур', 'Передняя эластичная шнуровка удерживает ветровку на переходе.', 'TR-002.png', 428000);
INSERT INTO product VALUES ('TR-003', 1, 'Рюкзак «Листопад»', 'Земляника', 'Полиэстер 450D, сетка', 'Боковые карманы для фляг и передний карман с изогнутой молнией.', 'TR-003.png', 386000);
INSERT INTO product VALUES ('TR-004', 1, 'Рюкзак «Черника»', 'Лесная артель', 'Полиэстер с полиуретановой пропиткой', 'Вход в основное отделение сворачивается и фиксируется ремнём.', 'TR-004.png', 512000);
INSERT INTO product VALUES ('TR-005', 1, 'Рюкзак «Зарница»', 'Речной берег', 'Нейлон 330D, полиэстер', 'Основное отделение открывается по периметру для удобной укладки вещей.', 'TR-005.png', 475000);
INSERT INTO subcategory VALUES (NULL, 1, 'Треккинговые рюкзаки');
INSERT INTO product VALUES ('TR-006', 2, 'Рюкзак «Перевал»', 'Скальный двор', 'Нейлон 420D, сетка', 'Верхний клапан и фронтальный сетчатый карман для вещей в дороге.', 'TR-006.png', 888000);
INSERT INTO product VALUES ('TR-007', 2, 'Рюкзак «Горизонт»', 'Белый склон', 'Полиэстер 600D, алюминиевые латы', 'Два объёмных боковых кармана и регулируемая спинка.', 'TR-007.png', 1249000);
INSERT INTO product VALUES ('TR-008', 2, 'Рюкзак «Лесник»', 'Лесная артель', 'Нейлон рипстоп 420D', 'Сворачиваемая горловина защищает содержимое от брызг.', 'TR-008.png', 1098000);
INSERT INTO product VALUES ('TR-009', 2, 'Рюкзак «Рассвет»', 'Земляника', 'Нейлон 500D, вспененный полиэтилен', 'Клапан регулируется по высоте, на поясном ремне предусмотрены карманы.', 'TR-009.png', 1376000);
INSERT INTO product VALUES ('TR-010', 2, 'Рюкзак «Камень»', 'Скальный двор', 'Полиэстер 600D, алюминиевые латы', 'Боковые стяжки фиксируют груз, широкий пояс распределяет нагрузку.', 'TR-010.png', 1485000);
INSERT INTO category VALUES (NULL, 'Укрытия');
INSERT INTO subcategory VALUES (NULL, 2, 'Палатки');
INSERT INTO product VALUES ('TR-011', 3, 'Палатка «Роща»', 'Белый склон', 'Полиэстер 68D, дуги из алюминия', 'Самонесущая полусфера с перекрёстными дугами и тамбуром.', 'TR-011.png', 1120000);
INSERT INTO product VALUES ('TR-012', 3, 'Палатка «Песчаник»', 'Вольный ветер', 'Полиэстер 75D, дуги из дюралюминия', 'Туннельная конструкция на трёх дугах с торцевым входом.', 'TR-012.png', 1584000);
INSERT INTO product VALUES ('TR-013', 3, 'Палатка «Седловина»', 'Скальный двор', 'Силиконизированный нейлон, алюминий', 'Низкий купол с перекрёстными дугами и тамбуром для снаряжения.', 'TR-013.png', 2249000);
INSERT INTO product VALUES ('TR-014', 3, 'Палатка «Уголёк»', 'Северная нить', 'Полиэстер 75D, алюминий', 'Двухслойная полусфера с боковым тамбуром.', 'TR-014.png', 1356000);
INSERT INTO product VALUES ('TR-015', 3, 'Палатка «Слобода»', 'Тихий лагерь', 'Полиэстер 190T, стальной каркас', 'Высокая кемпинговая палатка с почти вертикальными стенками.', 'TR-015.png', 2690000);
INSERT INTO product VALUES ('TR-016', 3, 'Палатка «Ельник»', 'Белый склон', 'Нейлон 70D с пропиткой, алюминий', 'Туннельная палатка с удлинённым передним тамбуром для рюкзаков.', 'TR-016.png', 1870000);
INSERT INTO subcategory VALUES (NULL, 2, 'Тенты');
INSERT INTO product VALUES ('TR-017', 4, 'Тент «Жнивьё»', 'Вольный ветер', 'Полиэстер рипстоп, полиуретановое покрытие', 'Прямоугольное полотнище для двускатной установки между опорами.', 'TR-017.png', 420000);
INSERT INTO product VALUES ('TR-018', 4, 'Тент «Поляна»', 'Тихий лагерь', 'Нейлон 70D, стропа', 'Шестиугольный тент с усиленными точками крепления растяжек.', 'TR-018.png', 568000);
INSERT INTO product VALUES ('TR-019', 4, 'Тент «Терракота»', 'Земляника', 'Полиэстер 210T с пропиткой', 'Квадратный тент с центральной петлёй можно установить домиком.', 'TR-019.png', 648000);
INSERT INTO product VALUES ('TR-020', 4, 'Тент «Стриж»', 'Речной берег', 'Силиконизированный нейлон 40D', 'Ромбовидное укрытие с двумя основными точками подвеса.', 'TR-020.png', 517000);
INSERT INTO product VALUES ('TR-021', 4, 'Тент «Дюна»', 'Тихий лагерь', 'Полиэстер 300D, стальные стойки', 'Широкий групповой навес на четырёх опорах.', 'TR-021.png', 982000);
INSERT INTO category VALUES (NULL, 'Спальное снаряжение');
INSERT INTO subcategory VALUES (NULL, 3, 'Спальные мешки');
INSERT INTO product VALUES ('TR-022', 5, 'Спальник «Озеро»', 'Северная нить', 'Нейлон 40D, полиэфирное волокно', 'Кокон с капюшоном и поперечными секциями утеплителя.', 'TR-022.png', 768000);
INSERT INTO product VALUES ('TR-023', 5, 'Спальник «Костёр»', 'Белый склон', 'Полиэстер рипстоп, синтетический пух', 'Тёплый кокон с диагональной стёжкой и планкой вдоль молнии.', 'TR-023.png', 895000);
INSERT INTO product VALUES ('TR-024', 5, 'Спальник «Опушка»', 'Лесная артель', 'Полиэстер 190T, полая синтетическая нить', 'Прямоугольный мешок расстёгивается в одеяло.', 'TR-024.png', 593000);
INSERT INTO product VALUES ('TR-025', 5, 'Спальник «Сумерки»', 'Северная нить', 'Нейлон 30D, микроволокно', 'Зауженный кокон с регулируемым капюшоном и мягкой подкладкой.', 'TR-025.png', 928000);
INSERT INTO product VALUES ('TR-026', 5, 'Спальник «Морошка»', 'Земляника', 'Полиэстер 210T, холлофайбер', 'Мешок-одеяло с боковой молнией и карманом для мелочей.', 'TR-026.png', 624000);
INSERT INTO subcategory VALUES (NULL, 3, 'Коврики');
INSERT INTO product VALUES ('TR-027', 6, 'Коврик «Лишайник»', 'Лесная артель', 'Вспененный полиэтилен', 'Ячеистый складной коврик собирается гармошкой.', 'TR-027.png', 189000);
INSERT INTO product VALUES ('TR-028', 6, 'Коврик «Волна»', 'Речной берег', 'Нейлон 40D, термополиуретан', 'Надувной прямоугольный коврик с поперечными камерами и клапаном.', 'TR-028.png', 497000);
INSERT INTO product VALUES ('TR-029', 6, 'Коврик «Глина»', 'Тихий лагерь', 'Полиэстер 75D, открытоячеистая пена', 'Самонадувающийся коврик с округлыми углами и поворотным клапаном.', 'TR-029.png', 546000);
INSERT INTO product VALUES ('TR-030', 6, 'Коврик «Олива»', 'Вольный ветер', 'Двухслойный вспененный полиэтилен', 'Гладкий пенополиэтиленовый коврик сворачивается в рулон.', 'TR-030.png', 132000);
INSERT INTO product VALUES ('TR-031', 6, 'Коврик «Слива»', 'Северная нить', 'Нейлон 30D, термополиуретан', 'Зауженный надувной коврик с продольными камерами.', NULL, 648000);
INSERT INTO variant VALUES (NULL, '12 л');
INSERT INTO variant VALUES (NULL, '15 л');
INSERT INTO variant VALUES (NULL, '20 л');
INSERT INTO variant VALUES (NULL, '25 л');
INSERT INTO variant VALUES (NULL, '18 л');
INSERT INTO variant VALUES (NULL, '22 л');
INSERT INTO variant VALUES (NULL, '28 л');
INSERT INTO variant VALUES (NULL, '30 л');
INSERT INTO variant VALUES (NULL, '35 л');
INSERT INTO variant VALUES (NULL, '40 л');
INSERT INTO variant VALUES (NULL, '45 л');
INSERT INTO variant VALUES (NULL, '50 л');
INSERT INTO variant VALUES (NULL, '60 л');
INSERT INTO variant VALUES (NULL, '70 л');
INSERT INTO variant VALUES (NULL, '80 л');
INSERT INTO variant VALUES (NULL, '95 л');
INSERT INTO variant VALUES (NULL, '1 место');
INSERT INTO variant VALUES (NULL, '2 места');
INSERT INTO variant VALUES (NULL, '3 места');
INSERT INTO variant VALUES (NULL, '4 места');
INSERT INTO variant VALUES (NULL, '5 мест');
INSERT INTO variant VALUES (NULL, '6 мест');
INSERT INTO variant VALUES (NULL, '8 мест');
INSERT INTO variant VALUES (NULL, '10 мест');
INSERT INTO variant VALUES (NULL, '160 см');
INSERT INTO variant VALUES (NULL, '175 см');
INSERT INTO variant VALUES (NULL, '190 см');
INSERT INTO variant VALUES (NULL, '170 см');
INSERT INTO variant VALUES (NULL, '185 см');
INSERT INTO variant VALUES (NULL, '200 см');
INSERT INTO variant VALUES (NULL, '150 см');
INSERT INTO variant VALUES (NULL, '165 см');
INSERT INTO variant VALUES (NULL, '180 см');
INSERT INTO variant VALUES (NULL, '195 см');
INSERT INTO variant VALUES (NULL, '210 см');
INSERT INTO stock_item VALUES (NULL, 'TR-001', 1, 0);
INSERT INTO stock_item VALUES (NULL, 'TR-001', 2, 0);
INSERT INTO stock_item VALUES (NULL, 'TR-001', 3, 0);
INSERT INTO stock_item VALUES (NULL, 'TR-002', 2, 0);
INSERT INTO stock_item VALUES (NULL, 'TR-002', 3, 1);
INSERT INTO stock_item VALUES (NULL, 'TR-002', 4, 2);
INSERT INTO stock_item VALUES (NULL, 'TR-003', 5, 0);
INSERT INTO stock_item VALUES (NULL, 'TR-003', 6, 2);
INSERT INTO stock_item VALUES (NULL, 'TR-003', 7, 1);
INSERT INTO stock_item VALUES (NULL, 'TR-004', 3, 1);
INSERT INTO stock_item VALUES (NULL, 'TR-004', 4, 1);
INSERT INTO stock_item VALUES (NULL, 'TR-004', 8, 2);
INSERT INTO stock_item VALUES (NULL, 'TR-005', 6, 1);
INSERT INTO stock_item VALUES (NULL, 'TR-005', 7, 2);
INSERT INTO stock_item VALUES (NULL, 'TR-005', 8, 2);
INSERT INTO stock_item VALUES (NULL, 'TR-006', 9, 1);
INSERT INTO stock_item VALUES (NULL, 'TR-006', 10, 2);
INSERT INTO stock_item VALUES (NULL, 'TR-006', 11, 3);
INSERT INTO stock_item VALUES (NULL, 'TR-007', 12, 5);
INSERT INTO stock_item VALUES (NULL, 'TR-007', 13, 4);
INSERT INTO stock_item VALUES (NULL, 'TR-007', 14, 2);
INSERT INTO stock_item VALUES (NULL, 'TR-008', 10, 2);
INSERT INTO stock_item VALUES (NULL, 'TR-008', 12, 1);
INSERT INTO stock_item VALUES (NULL, 'TR-008', 13, 8);
INSERT INTO stock_item VALUES (NULL, 'TR-009', 13, 3);
INSERT INTO stock_item VALUES (NULL, 'TR-009', 14, 9);
INSERT INTO stock_item VALUES (NULL, 'TR-009', 15, 5);
INSERT INTO stock_item VALUES (NULL, 'TR-010', 14, 4);
INSERT INTO stock_item VALUES (NULL, 'TR-010', 15, 7);
INSERT INTO stock_item VALUES (NULL, 'TR-010', 16, 8);
INSERT INTO stock_item VALUES (NULL, 'TR-011', 17, 2);
INSERT INTO stock_item VALUES (NULL, 'TR-011', 18, 4);
INSERT INTO stock_item VALUES (NULL, 'TR-011', 19, 6);
INSERT INTO stock_item VALUES (NULL, 'TR-012', 18, 0);
INSERT INTO stock_item VALUES (NULL, 'TR-012', 19, 1);
INSERT INTO stock_item VALUES (NULL, 'TR-012', 20, 0);
INSERT INTO stock_item VALUES (NULL, 'TR-013', 17, 8);
INSERT INTO stock_item VALUES (NULL, 'TR-013', 18, 6);
INSERT INTO stock_item VALUES (NULL, 'TR-013', 19, 5);
INSERT INTO stock_item VALUES (NULL, 'TR-014', 18, 3);
INSERT INTO stock_item VALUES (NULL, 'TR-014', 19, 1);
INSERT INTO stock_item VALUES (NULL, 'TR-014', 20, 2);
INSERT INTO stock_item VALUES (NULL, 'TR-015', 20, 1);
INSERT INTO stock_item VALUES (NULL, 'TR-015', 21, 3);
INSERT INTO stock_item VALUES (NULL, 'TR-015', 22, 2);
INSERT INTO stock_item VALUES (NULL, 'TR-016', 18, 12);
INSERT INTO stock_item VALUES (NULL, 'TR-016', 19, 2);
INSERT INTO stock_item VALUES (NULL, 'TR-016', 20, 1);
INSERT INTO stock_item VALUES (NULL, 'TR-017', 18, 4);
INSERT INTO stock_item VALUES (NULL, 'TR-017', 20, 2);
INSERT INTO stock_item VALUES (NULL, 'TR-017', 22, 7);
INSERT INTO stock_item VALUES (NULL, 'TR-018', 20, 0);
INSERT INTO stock_item VALUES (NULL, 'TR-018', 22, 2);
INSERT INTO stock_item VALUES (NULL, 'TR-018', 23, 0);
INSERT INTO stock_item VALUES (NULL, 'TR-019', 20, 4);
INSERT INTO stock_item VALUES (NULL, 'TR-019', 22, 1);
INSERT INTO stock_item VALUES (NULL, 'TR-019', 23, 7);
INSERT INTO stock_item VALUES (NULL, 'TR-020', 17, 2);
INSERT INTO stock_item VALUES (NULL, 'TR-020', 18, 0);
INSERT INTO stock_item VALUES (NULL, 'TR-020', 19, 4);
INSERT INTO stock_item VALUES (NULL, 'TR-021', 22, 1);
INSERT INTO stock_item VALUES (NULL, 'TR-021', 23, 4);
INSERT INTO stock_item VALUES (NULL, 'TR-021', 24, 3);
INSERT INTO stock_item VALUES (NULL, 'TR-022', 25, 4);
INSERT INTO stock_item VALUES (NULL, 'TR-022', 26, 5);
INSERT INTO stock_item VALUES (NULL, 'TR-022', 27, 3);
INSERT INTO stock_item VALUES (NULL, 'TR-023', 28, 0);
INSERT INTO stock_item VALUES (NULL, 'TR-023', 29, 1);
INSERT INTO stock_item VALUES (NULL, 'TR-023', 30, 3);
INSERT INTO stock_item VALUES (NULL, 'TR-024', 31, 10);
INSERT INTO stock_item VALUES (NULL, 'TR-024', 32, 6);
INSERT INTO stock_item VALUES (NULL, 'TR-024', 33, 2);
INSERT INTO stock_item VALUES (NULL, 'TR-025', 26, 1);
INSERT INTO stock_item VALUES (NULL, 'TR-025', 34, 7);
INSERT INTO stock_item VALUES (NULL, 'TR-025', 35, 5);
INSERT INTO stock_item VALUES (NULL, 'TR-026', 33, 2);
INSERT INTO stock_item VALUES (NULL, 'TR-026', 30, 1);
INSERT INTO stock_item VALUES (NULL, 'TR-026', 35, 0);
INSERT INTO stock_item VALUES (NULL, 'TR-027', 25, 4);
INSERT INTO stock_item VALUES (NULL, 'TR-027', 33, 6);
INSERT INTO stock_item VALUES (NULL, 'TR-027', 30, 2);
INSERT INTO stock_item VALUES (NULL, 'TR-028', 32, 3);
INSERT INTO stock_item VALUES (NULL, 'TR-028', 29, 6);
INSERT INTO stock_item VALUES (NULL, 'TR-028', 30, 2);
INSERT INTO stock_item VALUES (NULL, 'TR-029', 28, 2);
INSERT INTO stock_item VALUES (NULL, 'TR-029', 27, 8);
INSERT INTO stock_item VALUES (NULL, 'TR-029', 35, 7);
INSERT INTO stock_item VALUES (NULL, 'TR-030', 31, 2);
INSERT INTO stock_item VALUES (NULL, 'TR-030', 26, 9);
INSERT INTO stock_item VALUES (NULL, 'TR-030', 34, 5);
INSERT INTO stock_item VALUES (NULL, 'TR-031', 33, 3);
INSERT INTO stock_item VALUES (NULL, 'TR-031', 30, 7);
INSERT INTO app_user VALUES (NULL, 'm.belov', 'Белов', 'Максим', 'Андреевич', 'Администратор');
INSERT INTO app_user VALUES (NULL, 'a.smirnova', 'Смирнова', 'Алёна', 'Игоревна', 'Администратор');
INSERT INTO app_user VALUES (NULL, 'r.ushakov', 'Ушаков', 'Роман', 'Олегович', 'Администратор');
INSERT INTO app_user VALUES (NULL, 't.gromova', 'Громова', 'Тамара', 'Ильинична', 'Администратор');
INSERT INTO app_user VALUES (NULL, 'o.nosova', 'Носова', 'Ольга', 'Павловна', 'Менеджер');
INSERT INTO app_user VALUES (NULL, 'g.efimov', 'Ефимов', 'Глеб', 'Петрович', 'Менеджер');
INSERT INTO app_user VALUES (NULL, 'v.kirsanov', 'Кирсанов', 'Вадим', 'Ильич', 'Менеджер');
INSERT INTO app_user VALUES (NULL, 'v.mironova', 'Миронова', 'Вера', 'Юрьевна', 'Менеджер');
INSERT INTO app_user VALUES (NULL, 'l.mazur', 'Мазур', 'Лев', 'Антонович', 'Менеджер');
INSERT INTO app_user VALUES (NULL, 'm.sinitsyna', 'Синицына', 'Марина', 'Даниловна', 'Менеджер');
INSERT INTO app_user VALUES (NULL, 'a.chernov', 'Чернов', 'Андрей', 'Борисович', 'Менеджер');
INSERT INTO app_user VALUES (NULL, 'l.drozdova', 'Дроздова', 'Лидия', 'Викторовна', 'Авторизованный пользователь');
INSERT INTO app_user VALUES (NULL, 'p.safonov', 'Сафонов', 'Павел', 'Григорьевич', 'Авторизованный пользователь');
INSERT INTO app_user VALUES (NULL, 'a.tikhonova', 'Тихонова', 'Анна', 'Дмитриевна', 'Авторизованный пользователь');
INSERT INTO app_user VALUES (NULL, 'o.zimin', 'Зимин', 'Олег', 'Романович', 'Авторизованный пользователь');
INSERT INTO app_user VALUES (NULL, 'i.korneva', 'Корнева', 'Инга', 'Олеговна', 'Авторизованный пользователь');
INSERT INTO app_user VALUES (NULL, 'i.vlasov', 'Власов', 'Иван', 'Денисович', 'Авторизованный пользователь');
INSERT INTO app_user VALUES (NULL, 'i.gorina', 'Горина', 'Ирина', 'Владимировна', 'Авторизованный пользователь');
INSERT INTO app_user VALUES (NULL, 'a.davydov', 'Давыдов', 'Артур', 'Витальевич', 'Авторизованный пользователь');
INSERT INTO app_user VALUES (NULL, 'n.borisova', 'Борисова', 'Нина', 'Сергеевна', 'Авторизованный пользователь');
INSERT INTO sales_order VALUES (7001, '2027-04-12', 12);
INSERT INTO order_line VALUES (7001, 1, 1, 349000);
INSERT INTO order_line VALUES (7001, 32, 2, 1120000);
INSERT INTO order_line VALUES (7001, 81, 1, 189000);
INSERT INTO sales_order VALUES (7002, '2027-04-30', 13);
INSERT INTO order_line VALUES (7002, 8, 2, 386000);
INSERT INTO order_line VALUES (7002, 54, 1, 568000);
INSERT INTO order_line VALUES (7002, 70, 1, 593000);
INSERT INTO sales_order VALUES (7003, '2027-05-01', 14);
INSERT INTO order_line VALUES (7003, 6, 1, 428000);
INSERT INTO order_line VALUES (7003, 16, 1, 888000);
INSERT INTO order_line VALUES (7003, 38, 2, 2249000);
INSERT INTO sales_order VALUES (7004, '2027-05-04', 15);
INSERT INTO order_line VALUES (7004, 10, 1, 512000);
INSERT INTO order_line VALUES (7004, 29, 2, 1485000);
INSERT INTO order_line VALUES (7004, 69, 1, 895000);
INSERT INTO sales_order VALUES (7005, '2027-05-10', 16);
INSERT INTO order_line VALUES (7005, 32, 2, 1120000);
INSERT INTO order_line VALUES (7005, 42, 1, 1356000);
INSERT INTO order_line VALUES (7005, 49, 1, 420000);
INSERT INTO sales_order VALUES (7006, '2027-05-16', 17);
INSERT INTO order_line VALUES (7006, 21, 1, 1249000);
INSERT INTO order_line VALUES (7006, 43, 1, 2690000);
INSERT INTO order_line VALUES (7006, 65, 2, 768000);
INSERT INTO sales_order VALUES (7007, '2027-05-24', 18);
INSERT INTO order_line VALUES (7007, 25, 1, 1376000);
INSERT INTO order_line VALUES (7007, 56, 2, 648000);
INSERT INTO order_line VALUES (7007, 84, 1, 497000);
INSERT INTO sales_order VALUES (7008, '2027-05-31', 19);
INSERT INTO order_line VALUES (7008, 17, 2, 888000);
INSERT INTO order_line VALUES (7008, 63, 1, 982000);
INSERT INTO order_line VALUES (7008, 73, 1, 928000);
INSERT INTO sales_order VALUES (7009, '2027-06-01', 20);
INSERT INTO order_line VALUES (7009, 15, 1, 356250);
INSERT INTO order_line VALUES (7009, 34, 1, 1188000);
INSERT INTO order_line VALUES (7009, 89, 2, 99000);
INSERT INTO sales_order VALUES (7010, '2027-06-01', 12);
INSERT INTO order_line VALUES (7010, 22, 1, 823500);
INSERT INTO order_line VALUES (7010, 59, 2, 387750);
INSERT INTO order_line VALUES (7010, 78, 1, 468000);
PRAGMA user_version = 1;
