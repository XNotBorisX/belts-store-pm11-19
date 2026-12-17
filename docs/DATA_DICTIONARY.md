# Словарь полей магазина ремней

Точные типы и ограничения определены в sql/01_schema.sql. PK — первичный ключ, FK — внешний ключ. Все таблицы InnoDB, UTF-8 utf8mb4_bin. Составные уникальные ключи обеспечивают однозначность подкатегории и модели, а также пары модели и маркировки.

## category — Категории ремней

| Поле | Тип | Условия |
|---|---|---|
| category_id | BIGINT | PRIMARY KEY AUTO_INCREMENT |
| name | VARCHAR(120) | NOT NULL |

uq_category_name — UNIQUE (name).

ck_category_name — CHECK (CHAR_LENGTH(TRIM(name)) > 0).

## subcategory — Подкатегории внутри категории

| Поле | Тип | Условия |
|---|---|---|
| subcategory_id | BIGINT | PRIMARY KEY AUTO_INCREMENT |
| category_id | BIGINT | NOT NULL |
| name | VARCHAR(120) | NOT NULL |

uq_subcategory — UNIQUE (category_id, name).

ck_subcategory_name — CHECK (CHAR_LENGTH(TRIM(name)) > 0).

fk_subcategory_category — FOREIGN KEY (category_id) REFERENCES category (category_id) ON DELETE RESTRICT ON UPDATE RESTRICT.

## manufacturer — Производители

| Поле | Тип | Условия |
|---|---|---|
| manufacturer_id | BIGINT | PRIMARY KEY AUTO_INCREMENT |
| name | VARCHAR(160) | NOT NULL |

uq_manufacturer_name — UNIQUE (name).

ck_manufacturer_name — CHECK (CHAR_LENGTH(TRIM(name)) > 0).

## size — Маркировки длины ремней

| Поле | Тип | Условия |
|---|---|---|
| size_id | BIGINT | PRIMARY KEY AUTO_INCREMENT |
| label | VARCHAR(40) | NOT NULL |

uq_size_label — UNIQUE (label).

ck_size_label — CHECK (CHAR_LENGTH(TRIM(label)) > 0).

## product — Модели ремней и текущие цены

| Поле | Тип | Условия |
|---|---|---|
| product_id | BIGINT | PRIMARY KEY AUTO_INCREMENT |
| subcategory_id | BIGINT | NOT NULL |
| manufacturer_id | BIGINT | NOT NULL |
| name | VARCHAR(255) | NOT NULL |
| image_path | VARCHAR(500) | NOT NULL DEFAULT '' |
| description | TEXT | NOT NULL |
| composition | TEXT | NOT NULL |
| price | DECIMAL(12,2) | NOT NULL |

uq_product_name_manufacturer — UNIQUE (name, manufacturer_id).

ck_product_name — CHECK (CHAR_LENGTH(TRIM(name)) > 0).

ck_product_price — CHECK (price > 0).

fk_product_subcategory — FOREIGN KEY (subcategory_id) REFERENCES subcategory (subcategory_id) ON DELETE RESTRICT ON UPDATE RESTRICT.

fk_product_manufacturer — FOREIGN KEY (manufacturer_id) REFERENCES manufacturer (manufacturer_id) ON DELETE RESTRICT ON UPDATE RESTRICT.

## stock_item — Остаток модели в конкретном размере

| Поле | Тип | Условия |
|---|---|---|
| item_id | BIGINT | PRIMARY KEY AUTO_INCREMENT |
| product_id | BIGINT | NOT NULL |
| size_id | BIGINT | NOT NULL |
| available | INT | NOT NULL |

uq_stock_product_size — UNIQUE (product_id, size_id).

ck_stock_available — CHECK (available >= 0).

fk_stock_product — FOREIGN KEY (product_id) REFERENCES product (product_id) ON DELETE RESTRICT ON UPDATE RESTRICT.

fk_stock_size — FOREIGN KEY (size_id) REFERENCES size (size_id) ON DELETE RESTRICT ON UPDATE RESTRICT.

## app_role — Роли клиентов

| Поле | Тип | Условия |
|---|---|---|
| role_id | BIGINT | PRIMARY KEY AUTO_INCREMENT |
| name | VARCHAR(80) | NOT NULL |

uq_role_name — UNIQUE (name).

ck_role_name — CHECK (CHAR_LENGTH(TRIM(name)) > 0).

## customer — Клиенты

| Поле | Тип | Условия |
|---|---|---|
| customer_id | BIGINT | PRIMARY KEY AUTO_INCREMENT |
| login | VARCHAR(120) | NOT NULL |
| last_name | VARCHAR(120) | NOT NULL |
| first_name | VARCHAR(120) | NOT NULL |
| patronymic | VARCHAR(120) | NOT NULL DEFAULT '' |
| role_id | BIGINT | NOT NULL |

uq_customer_login — UNIQUE (login).

ck_customer_login — CHECK (CHAR_LENGTH(TRIM(login)) > 0).

ck_customer_last_name — CHECK (CHAR_LENGTH(TRIM(last_name)) > 0).

ck_customer_first_name — CHECK (CHAR_LENGTH(TRIM(first_name)) > 0).

fk_customer_role — FOREIGN KEY (role_id) REFERENCES app_role (role_id) ON DELETE RESTRICT ON UPDATE RESTRICT.

## sales_order — Заголовки исторических заказов

| Поле | Тип | Условия |
|---|---|---|
| order_id | BIGINT | PRIMARY KEY |
| customer_id | BIGINT | NOT NULL |
| ordered_at | DATETIME | NOT NULL |

ck_sales_order_id — CHECK (order_id > 0).

fk_sales_order_customer — FOREIGN KEY (customer_id) REFERENCES customer (customer_id) ON DELETE RESTRICT ON UPDATE RESTRICT.

## order_line — Строки исторических заказов

| Поле | Тип | Условия |
|---|---|---|
| order_id | BIGINT | NOT NULL |
| item_id | BIGINT | NOT NULL |
| quantity | INT | NOT NULL |
| unit_price | DECIMAL(12,2) | NOT NULL |

ck_order_line_quantity — CHECK (quantity > 0).

ck_order_line_price — CHECK (unit_price > 0).

fk_order_line_order — FOREIGN KEY (order_id) REFERENCES sales_order (order_id) ON DELETE CASCADE ON UPDATE RESTRICT.

fk_order_line_stock — FOREIGN KEY (item_id) REFERENCES stock_item (item_id) ON DELETE RESTRICT ON UPDATE RESTRICT.

## Смысл и зависимости

category и subcategory классифицируют ремни. manufacturer хранит производителя, size — строковую маркировку длины. product содержит описание, состав, изображение и текущую цену модели. stock_item хранит неотрицательный остаток конкретной пары product_id и size_id.

customer хранит уникальный логин и ФИО. app_role описывает роль клиента в исходных данных. sales_order объединяет строки по исходному номеру заказа и хранит клиента и дату. order_line использует составной PK (order_id,item_id) и сохраняет положительное количество и цену покупки.

## Промежуточный слой и журнал

stg_products, stg_sizes, stg_stock, stg_users и stg_orders повторяют исходные поля CSV типом TEXT. source_file VARCHAR(80) задаётся по имени файла. source_row BIGINT UNSIGNED является PK с AUTO_INCREMENT, начинается с 2.

import_issue содержит source_file VARCHAR(80), source_row BIGINT UNSIGNED, issue_code VARCHAR(40), reason TEXT, disposition VARCHAR(20), old_value TEXT и new_value TEXT. Первичный ключ — (source_file,source_row,issue_code). Старое и новое значение могут быть NULL. Поле disposition принимает отметки «отклонено» и «исправлено» в процедуре и сценариях.

## Удаление

Внешние ключи используют RESTRICT. Единственное исключение — удаление заголовка sales_order каскадно удаляет его order_line. Удаление истории не меняет складские остатки.

## Представления

v_catalog связывает модель, категорию, производителя, маркировку и остаток. v_order_history показывает клиента, дату и строки с исторической ценой. v_control содержит шесть счётчиков, сумму остатков и историческую сумму.
