USE TechStoreDB;
SET NOCOUNT ON;
PRINT N'Проверка количества таблиц и внешних ключей';
SELECT (SELECT COUNT(*) FROM sys.tables WHERE is_ms_shipped=0) AS tables_count,
       (SELECT COUNT(*) FROM sys.foreign_keys) AS foreign_keys_count,
       (SELECT COUNT(*) FROM users) AS users_count,
       (SELECT COUNT(*) FROM products) AS products_count;
PRINT N'Проверка тестовых хешей и каскадных связей';
SELECT COUNT(*) AS pbkdf2_hashes FROM users WHERE password_hash LIKE N'10000.%.%';
SELECT name, delete_referential_action_desc FROM sys.foreign_keys
 WHERE name IN (N'FK_cart_items_products',N'FK_carts_users');
BEGIN TRY
 BEGIN TRAN;
 INSERT INTO products(seller_id,category_id,manufacturer_id,name,price,stock_quantity)
 VALUES(1,1,1,N'Некорректная цена',-1,1);
 ROLLBACK;
 PRINT N'ОШИБКА: отрицательная цена принята';
END TRY BEGIN CATCH
 IF @@TRANCOUNT>0 ROLLBACK;
 PRINT N'OK: отрицательная цена отклонена';
END CATCH;
BEGIN TRY
 BEGIN TRAN;
 INSERT INTO orders(user_id,seller_id,status) VALUES(2,1,N'new');
 ROLLBACK;
 PRINT N'ОШИБКА: собственный заказ принят';
END TRY BEGIN CATCH
 IF @@TRANCOUNT>0 ROLLBACK;
 PRINT N'OK: собственный заказ отклонен';
END CATCH;
BEGIN TRY
 BEGIN TRAN;
 INSERT INTO order_items(order_id,product_id,quantity,price) VALUES(1,5,1,100);
 ROLLBACK;
 PRINT N'ОШИБКА: чужой товар принят';
END TRY BEGIN CATCH
 IF @@TRANCOUNT>0 ROLLBACK;
 PRINT N'OK: чужой товар отклонен';
END CATCH;
