-- ПМ.11, вариант 19. Магазин ремней.
-- Выполнить один раз в выбранной пустой БД pm11_v19.
-- Для проверок и чистого развёртывания выбрать отдельную пустую БД.
SET NAMES utf8mb4 COLLATE utf8mb4_bin;

CREATE TABLE category (
    category_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(120) NOT NULL,
    CONSTRAINT uq_category_name UNIQUE (name),
    CONSTRAINT ck_category_name CHECK (CHAR_LENGTH(TRIM(name)) > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE subcategory (
    subcategory_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    category_id BIGINT NOT NULL,
    name VARCHAR(120) NOT NULL,
    CONSTRAINT uq_subcategory UNIQUE (category_id, name),
    CONSTRAINT ck_subcategory_name CHECK (CHAR_LENGTH(TRIM(name)) > 0),
    CONSTRAINT fk_subcategory_category FOREIGN KEY (category_id)
        REFERENCES category (category_id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE manufacturer (
    manufacturer_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(160) NOT NULL,
    CONSTRAINT uq_manufacturer_name UNIQUE (name),
    CONSTRAINT ck_manufacturer_name CHECK (CHAR_LENGTH(TRIM(name)) > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE size (
    size_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    label VARCHAR(40) NOT NULL,
    CONSTRAINT uq_size_label UNIQUE (label),
    CONSTRAINT ck_size_label CHECK (CHAR_LENGTH(TRIM(label)) > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE product (
    product_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    subcategory_id BIGINT NOT NULL,
    manufacturer_id BIGINT NOT NULL,
    name VARCHAR(255) NOT NULL,
    image_path VARCHAR(500) NOT NULL DEFAULT '',
    description TEXT NOT NULL,
    composition TEXT NOT NULL,
    price DECIMAL(12,2) NOT NULL,
    CONSTRAINT uq_product_name_manufacturer UNIQUE (name, manufacturer_id),
    CONSTRAINT ck_product_name CHECK (CHAR_LENGTH(TRIM(name)) > 0),
    CONSTRAINT ck_product_price CHECK (price > 0),
    CONSTRAINT fk_product_subcategory FOREIGN KEY (subcategory_id)
        REFERENCES subcategory (subcategory_id) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_product_manufacturer FOREIGN KEY (manufacturer_id)
        REFERENCES manufacturer (manufacturer_id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE stock_item (
    item_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    product_id BIGINT NOT NULL,
    size_id BIGINT NOT NULL,
    available INT NOT NULL,
    CONSTRAINT uq_stock_product_size UNIQUE (product_id, size_id),
    CONSTRAINT ck_stock_available CHECK (available >= 0),
    CONSTRAINT fk_stock_product FOREIGN KEY (product_id)
        REFERENCES product (product_id) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_stock_size FOREIGN KEY (size_id)
        REFERENCES size (size_id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE app_role (
    role_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(80) NOT NULL,
    CONSTRAINT uq_role_name UNIQUE (name),
    CONSTRAINT ck_role_name CHECK (CHAR_LENGTH(TRIM(name)) > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE customer (
    customer_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    login VARCHAR(120) NOT NULL,
    last_name VARCHAR(120) NOT NULL,
    first_name VARCHAR(120) NOT NULL,
    patronymic VARCHAR(120) NOT NULL DEFAULT '',
    role_id BIGINT NOT NULL,
    CONSTRAINT uq_customer_login UNIQUE (login),
    CONSTRAINT ck_customer_login CHECK (CHAR_LENGTH(TRIM(login)) > 0),
    CONSTRAINT ck_customer_last_name CHECK (CHAR_LENGTH(TRIM(last_name)) > 0),
    CONSTRAINT ck_customer_first_name CHECK (CHAR_LENGTH(TRIM(first_name)) > 0),
    CONSTRAINT fk_customer_role FOREIGN KEY (role_id)
        REFERENCES app_role (role_id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE sales_order (
    order_id BIGINT PRIMARY KEY,
    customer_id BIGINT NOT NULL,
    ordered_at DATETIME NOT NULL,
    CONSTRAINT ck_sales_order_id CHECK (order_id > 0),
    CONSTRAINT fk_sales_order_customer FOREIGN KEY (customer_id)
        REFERENCES customer (customer_id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE order_line (
    order_id BIGINT NOT NULL,
    item_id BIGINT NOT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(12,2) NOT NULL,
    PRIMARY KEY (order_id, item_id),
    CONSTRAINT ck_order_line_quantity CHECK (quantity > 0),
    CONSTRAINT ck_order_line_price CHECK (unit_price > 0),
    CONSTRAINT fk_order_line_order FOREIGN KEY (order_id)
        REFERENCES sales_order (order_id) ON DELETE CASCADE ON UPDATE RESTRICT,
    CONSTRAINT fk_order_line_stock FOREIGN KEY (item_id)
        REFERENCES stock_item (item_id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
