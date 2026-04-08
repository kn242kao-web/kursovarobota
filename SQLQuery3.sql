USE cosmetics_store;
GO

-- 1. НАЛАШТУВАННЯ ТИПІВ ДАНИХ ТА ОБМЕЖЕНЬ

ALTER TABLE Products ALTER COLUMN PriceProduct DECIMAL(18,2);
ALTER TABLE Orders ALTER COLUMN OrderCost DECIMAL(18,2);

ALTER TABLE Products ADD CONSTRAINT CHECK_PriceProduct_Pos CHECK (PriceProduct >= 0);
ALTER TABLE Orders ADD CONSTRAINT CHECK_OrderCost_Pos CHECK (OrderCost >= 0);
GO
-- 2. ТАБЛИЦЯ КОШИКА (CART)

IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Cart')
BEGIN
    CREATE TABLE Cart (
        CartID INT IDENTITY(1,1) PRIMARY KEY,
        CustomerID INT NOT NULL,
        ProductID INT NOT NULL,
        Quantity INT NOT NULL DEFAULT 1 CHECK (Quantity > 0),
        AddedDate DATETIME NOT NULL DEFAULT GETDATE(),
        FOREIGN KEY (CustomerID) REFERENCES Customers(Customer_id),
        FOREIGN KEY (ProductID) REFERENCES Products(Product_id)
    );
END
GO

-- 3. ЗБЕРЕЖЕНІ ПРОЦЕДУРИ (STORED PROCEDURES)

-- Авторизація або реєстрація покупця
CREATE PROCEDURE sp_AuthenticateCustomer
    @Email NVARCHAR(150),
    @FName NVARCHAR(20) = NULL,
    @SName NVARCHAR(20) = NULL,
    @Phone CHAR(12) = NULL,
    @Address NVARCHAR(150) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM Customers WHERE EmailCustomer = @Email)
    BEGIN
        SELECT * FROM Customers WHERE EmailCustomer = @Email;
    END
    ELSE
    BEGIN
        IF @FName IS NOT NULL AND @SName IS NOT NULL
        BEGIN
            INSERT INTO Customers (FNameCustomer, SNameCustomer, EmailCustomer, PhoneCustomer, AdressCustomer)
            VALUES (@FName, @SName, @Email, @Phone, @Address);
            SELECT * FROM Customers WHERE Customer_id = SCOPE_IDENTITY();
        END
    END
END;
GO

-- Отримання каталогу з фільтрацією та сортуванням
CREATE PROCEDURE sp_GetProductsWithCategory
    @CategoryID INT = NULL,
    @SearchText NVARCHAR(150) = NULL,
    @SortBy NVARCHAR(50) = 'Name'
AS
BEGIN
    DECLARE @SQL NVARCHAR(MAX);
    SET @SQL = 'SELECT p.*, c.NameCategory, b.NameBrand 
                FROM Products p 
                JOIN Categories c ON p.Category_id = c.Category_id 
                JOIN Brands b ON p.Brand_id = b.Brand_id 
                WHERE 1=1 ';

    IF @CategoryID IS NOT NULL SET @SQL += ' AND p.Category_id = @CategoryID ';
    IF @SearchText IS NOT NULL SET @SQL += ' AND p.NameProduct LIKE ''%'' + @SearchText + ''%'' ';

    SET @SQL += CASE 
        WHEN @SortBy = 'PriceAsc' THEN ' ORDER BY p.PriceProduct ASC'
        WHEN @SortBy = 'PriceDesc' THEN ' ORDER BY p.PriceProduct DESC'
        ELSE ' ORDER BY p.NameProduct ASC'
    END;

    EXEC sp_executesql @SQL, N'@CategoryID INT, @SearchText NVARCHAR(150)', @CategoryID, @SearchText;
END;
GO

-- Додавання до кошика з перевіркою залишку
CREATE PROCEDURE sp_AddToCart
    @CustomerID INT,
    @ProductID INT,
    @Quantity INT = 1
AS
BEGIN
    DECLARE @InStock INT = (SELECT StockQuantityProduct FROM Products WHERE Product_id = @ProductID);
    IF @InStock < @Quantity
    BEGIN
        SELECT 'ERROR' AS Status, N'Недостатньо товару на складі' AS Message;
        RETURN;
    END

    IF EXISTS (SELECT 1 FROM Cart WHERE CustomerID = @CustomerID AND ProductID = @ProductID)
        UPDATE Cart SET Quantity = Quantity + @Quantity WHERE CustomerID = @CustomerID AND ProductID = @ProductID;
    ELSE
        INSERT INTO Cart (CustomerID, ProductID, Quantity) VALUES (@CustomerID, @ProductID, @Quantity);

    SELECT 'SUCCESS' AS Status, N'Товар додано' AS Message;
END;
GO

-- Оформлення замовлення
CREATE PROCEDURE sp_CreateOrder
    @CustomerID INT,
    @ProductID INT,
    @Quantity INT,
    @Address NVARCHAR(150)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        DECLARE @Price MONEY = (SELECT PriceProduct FROM Products WHERE Product_id = @ProductID);
        DECLARE @Stock INT = (SELECT StockQuantityProduct FROM Products WHERE Product_id = @ProductID);

        IF @Stock < @Quantity 
        BEGIN
            SELECT 'ERROR' AS Status, N'Недостатньо на складі' AS Message;
            RETURN;
        END

        INSERT INTO Orders (DateOrder, DateOfReceiptOrder, Customer_id, QuantityOrder, Product_id, AdressOrder, OrderCost)
        VALUES (GETDATE(), DATEADD(day, 3, GETDATE()), @CustomerID, @Quantity, @ProductID, @Address, @Price * @Quantity);

        UPDATE Products SET StockQuantityProduct = StockQuantityProduct - @Quantity WHERE Product_id = @ProductID;

        SELECT 'SUCCESS' AS Status, N'Замовлення створено' AS Message;
    END TRY
    BEGIN CATCH
        SELECT 'ERROR' AS Status, ERROR_MESSAGE() AS Message;
    END CATCH
END;
GO

-- 4. ФУНКЦІЇ (FUNCTIONS)

CREATE FUNCTION fn_GetCartTotal(@CustomerID INT)
RETURNS MONEY
AS
BEGIN
    RETURN (SELECT ISNULL(SUM(p.PriceProduct * c.Quantity), 0)
            FROM Cart c JOIN Products p ON c.ProductID = p.Product_id
            WHERE c.CustomerID = @CustomerID);
END;
GO

-- 5. ПРЕДСТАВЛЕННЯ (VIEWS)

CREATE VIEW vw_OrdersFullInfo AS
SELECT o.Order_id, o.DateOrder, o.OrderCost, 
       c.FNameCustomer + ' ' + c.SNameCustomer AS CustomerName,
       p.NameProduct, cat.NameCategory
FROM Orders o
JOIN Customers c ON o.Customer_id = c.Customer_id
JOIN Products p ON o.Product_id = p.Product_id
JOIN Categories cat ON p.Category_id = cat.Category_id;
GO

-- 6. ТРИГЕРИ (TRIGGERS)

-- Захист товару від видалення, якщо є замовлення
CREATE TRIGGER trg_PreventProductDelete
ON Products
INSTEAD OF DELETE
AS
BEGIN
    IF EXISTS (SELECT 1 FROM Orders WHERE Product_id IN (SELECT Product_id FROM deleted))
    BEGIN
        RAISERROR (N'Неможливо видалити товар: на нього є активні замовлення', 16, 1);
        ROLLBACK TRANSACTION;
    END
    ELSE
    BEGIN
        DELETE FROM Products WHERE Product_id IN (SELECT Product_id FROM deleted);
    END
END;
GO