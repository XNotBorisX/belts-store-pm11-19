-- ПМ.11, вариант 19. Магазин ремней.
-- Выполнить в выбранной БД после успешного 03_import.sql.
SET NAMES utf8mb4 COLLATE utf8mb4_bin;

CREATE OR REPLACE VIEW v_catalog AS
SELECT p.product_id, p.name, c.name AS category,
       sc.name AS subcategory, m.name AS manufacturer,
       p.price, z.label AS size, s.available
FROM product p
JOIN subcategory sc ON sc.subcategory_id = p.subcategory_id
JOIN category c ON c.category_id = sc.category_id
JOIN manufacturer m ON m.manufacturer_id = p.manufacturer_id
JOIN stock_item s ON s.product_id = p.product_id
JOIN size z ON z.size_id = s.size_id;

CREATE OR REPLACE VIEW v_order_history AS
SELECT o.order_id, o.ordered_at, u.login,
       CONCAT_WS(' ',u.last_name,u.first_name,NULLIF(u.patronymic,'')) AS full_name,
       p.name, z.label AS size, l.quantity, l.unit_price,
       l.quantity * l.unit_price AS line_total
FROM sales_order o
JOIN customer u ON u.customer_id = o.customer_id
JOIN order_line l ON l.order_id = o.order_id
JOIN stock_item s ON s.item_id = l.item_id
JOIN product p ON p.product_id = s.product_id
JOIN size z ON z.size_id = s.size_id;

CREATE OR REPLACE VIEW v_control AS
SELECT
    (SELECT COUNT(*) FROM product) AS products,
    (SELECT COUNT(*) FROM size) AS sizes,
    (SELECT COUNT(*) FROM stock_item) AS stock_items,
    (SELECT COUNT(*) FROM customer) AS customers,
    (SELECT COUNT(*) FROM sales_order) AS orders,
    (SELECT COUNT(*) FROM order_line) AS order_lines,
    (SELECT COALESCE(SUM(available),0) FROM stock_item) AS stock_total,
    (SELECT COALESCE(SUM(quantity * unit_price),0) FROM order_line) AS history_total;

-- Координаты загруженных исходных строк.
SELECT 'products.csv' AS source_file, COUNT(*) AS rows_loaded,
       MIN(source_row) AS first_row, MAX(source_row) AS last_row FROM stg_products
UNION ALL SELECT 'sizes.csv',COUNT(*),MIN(source_row),MAX(source_row) FROM stg_sizes
UNION ALL SELECT 'stock.csv',COUNT(*),MIN(source_row),MAX(source_row) FROM stg_stock
UNION ALL SELECT 'users.csv',COUNT(*),MIN(source_row),MAX(source_row) FROM stg_users
UNION ALL SELECT 'orders.csv',COUNT(*),MIN(source_row),MAX(source_row) FROM stg_orders;

-- Ожидания из исходного промежуточного слоя: 19 и 119.00.
SELECT
    (SELECT SUM(CAST(available AS SIGNED)) FROM stg_stock) AS source_stock_total,
    (SELECT SUM(CAST(quantity AS SIGNED) * CAST(unit_price AS DECIMAL(12,2)))
     FROM stg_orders) AS source_history_total;

SELECT * FROM v_catalog ORDER BY product_id,size;
SELECT * FROM v_order_history ORDER BY order_id,name,size;
SELECT source_file,source_row,issue_code,reason,disposition,old_value,new_value
FROM import_issue ORDER BY source_file,source_row,issue_code;

-- Контроль принятого состояния и восстановленной БД.
-- Ожидается 5 | 2 | 10 | 2 | 1 | 1 | 19 | 119.00.
SELECT * FROM v_control;
