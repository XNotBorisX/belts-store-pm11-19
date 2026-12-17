-- Проверки варианта 19 в отдельной pm11_check_v19.
-- Каждый опыт выполнять отдельным блоком в SQL phpMyAdmin.
-- Ожидаемая ошибка останавливает текущий пакет запросов.
-- Импортировать весь этот файл одним действием не следует.

-- 1. До первого импорта в проверочную БД: две учебные ошибки.
UPDATE pm11_check_v19.stg_stock
SET name='Несуществующая модель' WHERE source_row=2;
UPDATE pm11_check_v19.stg_orders
SET quantity='0' WHERE source_row=2;
-- Далее импортировать 03_import.sql в pm11_check_v19.
-- Ожидается #1644 Import rejected.
-- Сохранить журнал как checks/rejections-before.csv до исправления.
SELECT source_file,source_row,issue_code,reason,disposition,old_value,new_value
FROM pm11_check_v19.import_issue ORDER BY source_file,source_row,issue_code;

-- 2. Записать решения и восстановить исходные значения.
INSERT INTO pm11_check_v19.import_issue
(source_file,source_row,issue_code,reason,disposition,old_value,new_value)
SELECT source_file,source_row,'name_corrected',
       'Восстановлено название из исходного CSV','исправлено',name,'Ремень кожаный'
FROM pm11_check_v19.stg_stock
WHERE source_row=2 AND name='Несуществующая модель'
UNION ALL
SELECT source_file,source_row,'quantity_corrected',
       'Восстановлено количество из исходного CSV','исправлено',quantity,'1'
FROM pm11_check_v19.stg_orders
WHERE source_row=2 AND quantity='0';
UPDATE pm11_check_v19.stg_stock
SET name='Ремень кожаный' WHERE source_row=2;
UPDATE pm11_check_v19.stg_orders
SET quantity='1' WHERE source_row=2;
CALL pm11_check_v19.import_checked();
-- Повторный вызов после успешного переноса отклоняется: предметные таблицы уже заполнены.
-- Экспортировать журнал исправлений как checks/import-issues.csv.

-- 3. Изменить текущую цену, проверить историю и восстановить цену одним блоком.
START TRANSACTION;
UPDATE pm11_check_v19.product SET price=price+17 WHERE name='Ремень кожаный';
SELECT 'after_change' AS phase,p.name,p.price AS current_price,
       l.unit_price AS purchase_price,
       (SELECT SUM(quantity*unit_price) FROM pm11_check_v19.order_line) AS history_total
FROM pm11_check_v19.order_line l
JOIN pm11_check_v19.stock_item s ON s.item_id=l.item_id
JOIN pm11_check_v19.product p ON p.product_id=s.product_id;
ROLLBACK;
SELECT 'after_rollback' AS phase,p.name,p.price AS current_price,
       l.unit_price AS purchase_price,
       (SELECT SUM(quantity*unit_price) FROM pm11_check_v19.order_line) AS history_total
FROM pm11_check_v19.order_line l
JOIN pm11_check_v19.stock_item s ON s.item_id=l.item_id
JOIN pm11_check_v19.product p ON p.product_id=s.product_id;

-- 4. Выполнить отдельно. Ожидается #1062 uq_stock_product_size.
INSERT INTO pm11_check_v19.stock_item(product_id,size_id,available)
SELECT product_id,size_id,available FROM pm11_check_v19.stock_item
ORDER BY item_id LIMIT 1;

-- 5. Выполнить отдельно. Ожидается #4025 ck_stock_available.
UPDATE pm11_check_v19.stock_item SET available=-1 ORDER BY item_id LIMIT 1;

-- 6. Выполнить отдельно. Ожидается #1452 fk_stock_product.
UPDATE pm11_check_v19.stock_item
SET product_id=(SELECT MAX(product_id)+1 FROM pm11_check_v19.product)
ORDER BY item_id LIMIT 1;

-- 7. Выполнить после трёх отказов. Ожидаются 5,2,10,2,1,1,19,119.00.
SELECT
 (SELECT COUNT(*) FROM pm11_check_v19.product) AS products,
 (SELECT COUNT(*) FROM pm11_check_v19.size) AS sizes,
 (SELECT COUNT(*) FROM pm11_check_v19.stock_item) AS stock_items,
 (SELECT COUNT(*) FROM pm11_check_v19.customer) AS customers,
 (SELECT COUNT(*) FROM pm11_check_v19.sales_order) AS orders,
 (SELECT COUNT(*) FROM pm11_check_v19.order_line) AS order_lines,
 (SELECT SUM(available) FROM pm11_check_v19.stock_item) AS stock_total,
 (SELECT SUM(quantity*unit_price) FROM pm11_check_v19.order_line) AS history_total;
