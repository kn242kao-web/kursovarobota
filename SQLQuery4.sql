CREATE PROCEDURE sp_GetProductSalesStats
AS
BEGIN
    SET NOCOUNT ON;

    SELECT 
        p.Product_id AS 'ID',
        p.NameProduct AS 'Назва товару',
        c.NameCategory AS 'Категорія',
        ISNULL(SUM(o.QuantityOrder), 0) AS 'Продано одиниць',
        ISNULL(SUM(o.QuantityOrder * p.PriceProduct), 0) AS 'Загальний прибуток (грн)',
        p.StockQuantityProduct AS 'Залишок на складі'
    FROM Products p
    LEFT JOIN Categories c ON p.Category_id = c.Category_id
    LEFT JOIN Orders o ON p.Product_id = o.Product_id
    GROUP BY 
        p.Product_id, 
        p.NameProduct, 
        c.NameCategory, 
        p.StockQuantityProduct
    ORDER BY [Загальний прибуток (грн)] DESC;
END;

CREATE PROCEDURE sp_GetTopCustomers
AS
BEGIN
    SET NOCOUNT ON;

    SELECT TOP 10 
        c.Customer_id AS 'ID',
        c.FNameCustomer AS 'Клієнт',
        c.EmailCustomer AS 'Email',
        COUNT(o.Order_id) AS 'Кількість замовлень',
        SUM(o.QuantityOrder * p.PriceProduct) AS 'Сума покупок (грн)'
    FROM Customers c
    JOIN Orders o ON c.Customer_id = o.Customer_id
    JOIN Products p ON o.Product_id = p.Product_id
    GROUP BY 
        c.Customer_id, 
        c.FNameCustomer, 
        c.EmailCustomer
    ORDER BY [Сума покупок (грн)] DESC;
END;

GO
CREATE TRIGGER trg_AfterOrderInsert
ON Orders
AFTER INSERT
AS
BEGIN
    UPDATE Products
    SET StockQuantityProduct = StockQuantityProduct - inserted.QuantityOrder
    FROM inserted
    WHERE Products.Product_id = inserted.Product_id
END

GO
CREATE TRIGGER trg_CheckStockLevels
ON Products
AFTER UPDATE
AS
BEGIN
    IF EXISTS (SELECT * FROM Products WHERE StockQuantityProduct < 0)
    BEGIN
        ROLLBACK TRANSACTION
        RAISERROR ('Помилка: недостатня кількість товару на складі!', 16, 1)
    END
END

CREATE VIEW View_ProductDetails AS
SELECT p.NameProduct, b.NameBrand, c.NameCategory, p.PriceProduct, p.StockQuantityProduct
FROM Products p
JOIN Brands b ON p.Brand_id = b.Brand_id
JOIN Categories c ON p.Category_id = c.Category_id;
