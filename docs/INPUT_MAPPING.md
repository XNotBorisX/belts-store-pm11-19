# Источники и поля варианта 19

Предметная область — «Магазин ремней». Источники находятся в data/variant-19. Заголовок CSV занимает первую запись, первая запись данных получает source_row=2. Имена файлов сохраняются в source_file.

Карта использует соответствие заголовков XLSX учебного образца и CSV своего варианта. Исходными данными этого проекта являются предоставленные CSV.

| XLSX образца и исходный заголовок | CSV и поле | Таблица и поле назначения |
|---|---|---|
| Products_import.xlsx — Категория | products.csv — category | category.name |
| Products_import.xlsx — Подкатегория | products.csv — subcategory | subcategory.name |
| Products_import.xlsx — Изображение | products.csv — image_path | product.image_path |
| Products_import.xlsx — Наименование товара | products.csv — name | product.name |
| Products_import.xlsx — Производство | products.csv — manufacturer | manufacturer.name |
| Products_import.xlsx — Описание | products.csv — description | product.description |
| Products_import.xlsx — Состав | products.csv — composition | product.composition |
| Products_import.xlsx — Цена | products.csv — price | product.price |
| Sizes_import.xlsx — Размер | sizes.csv — label | size.label |
| Stock_Items_import.xlsx — Наименование товара | stock.csv — name | stock_item.product_id через product.name |
| Stock_Items_import.xlsx — Производство | stock.csv — manufacturer | уточнение product через manufacturer.name |
| Stock_Items_import.xlsx — Размер | stock.csv — size | stock_item.size_id через size.label |
| Stock_Items_import.xlsx — Количество доступное для заказа | stock.csv — available | stock_item.available |
| Users_import.xlsx — Фамилия | users.csv — last_name | customer.last_name |
| Users_import.xlsx — Имя | users.csv — first_name | customer.first_name |
| Users_import.xlsx — Отчетсво | users.csv — patronymic | customer.patronymic |
| Users_import.xlsx — Логин | users.csv — login | customer.login |
| Users_import.xlsx — Роль | users.csv — role | app_role.name |
| Orders_import.xlsx — Номер заказа | orders.csv — order_id | sales_order.order_id и order_line.order_id |
| Orders_import.xlsx — Дата заказа | orders.csv — ordered_at | sales_order.ordered_at |
| Orders_import.xlsx — ФИО | orders.csv — full_name | sales_order.customer_id через ФИО customer |
| Orders_import.xlsx — Категория | orders.csv — category | проверка product через subcategory и category |
| Orders_import.xlsx — Наименование товара | orders.csv — name | order_line.item_id через модель |
| Orders_import.xlsx — Производство | orders.csv — manufacturer | уточнение модели |
| Orders_import.xlsx — Размер | orders.csv — size | order_line.item_id через модель и маркировку |
| Orders_import.xlsx — Количество | orders.csv — quantity | order_line.quantity |
| Orders_import.xlsx — Цена за единицу | orders.csv — unit_price | order_line.unit_price |

## Преобразования и сверка

CSV имеют UTF-8, разделитель запятую и двойные кавычки для текстов с запятыми. Маркировки «90 см» и «100 см» сохраняются строками. Пустой путь изображения и пустое отчество допустимы. Дата заказа — 2026-09-01 10:00:00.

Сначала поля CSV хранятся в stg_таблицах как TEXT. Проверка предшествует преобразованию чисел и ссылок. Модель определяется парой названия и производителя, складская позиция — этой моделью и размером, клиент в истории — полным ФИО.

Контроль исходников — products 5, sizes 2, stock 10, users 2, orders 1. Сумма остатков stock.csv равна 19. Сумма quantity × unit_price из orders.csv равна 119.00. В наборе одна строка одного заказа.

Историческая цена берётся из orders.csv. Ошибки вносились только в проверочную копию промежуточных таблиц: stock.csv, source_row=2 — неверное имя; orders.csv, source_row=2 — quantity=0. Восстановление зафиксировано в checks/import-issues.csv.
