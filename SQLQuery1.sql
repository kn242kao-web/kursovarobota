USE cosmetics_store;

CREATE TABLE Postachalnik
(
    Postach_id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    NamePostach NVARCHAR(150) NOT NULL CONSTRAINT check_NamePostach CHECK (NamePostach LIKE '[А-яA-z]%'),
    PhonePostach CHAR(12) NOT NULL CONSTRAINT check_PhonePostach CHECK (PhonePostach LIKE '([0-9][0-9][0-9])[0-9][0-9][0-9][0-9][0-9][0-9][0-9]'),
    AdressPostach NVARCHAR(250) NOT NULL,
    EmailPostach NVARCHAR(150) NOT NULL CONSTRAINT check_EmailPostach CHECK (EmailPostach LIKE '%_@%.%'),
    CityPostach NVARCHAR(150) NOT NULL CONSTRAINT check_CityPostach CHECK (CityPostach LIKE 'м. [А-яA-z]%'),
    CountryPostach NVARCHAR(150) NOT NULL CONSTRAINT check_CountryPostach CHECK (CountryPostach LIKE '[А-яA-z]%')
);
CREATE TABLE ProductRatings
(
    Rating_id INT IDENTITY(1,1) PRIMARY KEY,
    Product_id INT NOT NULL,
    Customer_id INT NOT NULL,
    RatingValue INT NOT NULL CONSTRAINT check_RatingValue CHECK (RatingValue BETWEEN 1 AND 5),
    ReviewText NVARCHAR(500),
    DateRated DATETIME DEFAULT GETDATE(),
    
    CONSTRAINT FK_Rating_Product FOREIGN KEY (Product_id) REFERENCES Products(Product_id),
    CONSTRAINT FK_Rating_Customer FOREIGN KEY (Customer_id) REFERENCES Customers(Customer_id)
);
CREATE TABLE Categories
(
    Category_id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    NameCategory NVARCHAR(150) NOT NULL CONSTRAINT check_NameCategory CHECK (NameCategory LIKE '[А-яA-z]%'),
    DescriptionCategory NVARCHAR(50)
);

CREATE TABLE Customers
(
    Customer_id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    FNameCustomer NVARCHAR(20) NOT NULL CONSTRAINT check_FNameCustomer CHECK (FNameCustomer LIKE '[А-яA-z]%'),
    SNameCustomer NVARCHAR(20) NOT NULL CONSTRAINT check_SNameCustomer CHECK (SNameCustomer LIKE '[А-яA-z]%'),
    EmailCustomer NVARCHAR(150) NOT NULL CONSTRAINT check_EmailCustomer CHECK (EmailCustomer LIKE '%_@%.%'),
    PhoneCustomer CHAR(12) NOT NULL CONSTRAINT check_PhoneCustomer CHECK (PhoneCustomer LIKE '([0-9][0-9][0-9])[0-9][0-9][0-9][0-9][0-9][0-9][0-9]'),
    AdressCustomer NVARCHAR(150) NOT NULL
);

CREATE TABLE Brands
(
    Brand_id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    NameBrand NVARCHAR(150) NOT NULL CONSTRAINT check_NameBrand CHECK (NameBrand LIKE '[А-яA-z]%'),
    CountryBrand NVARCHAR(150) NOT NULL CONSTRAINT check_CountryBrand CHECK (CountryBrand LIKE '[А-яA-z]%')
);


CREATE TABLE Products
(
    Product_id INT IDENTITY(1,1) NOT NULL PRIMARY KEY, 
    NameProduct NVARCHAR(150) NOT NULL CONSTRAINT check_NameProduct CHECK (NameProduct LIKE '[А-яA-z]%'), 
    DescriptionProduct NVARCHAR(350) NOT NULL CONSTRAINT check_DescriptionProduct CHECK (DescriptionProduct LIKE '[А-яA-z]%'), 
    PriceProduct MONEY NOT NULL CONSTRAINT check_PriceProduct CHECK (PriceProduct > 0),
    StockQuantityProduct INT NOT NULL DEFAULT 0 CONSTRAINT check_StockQuantityProduct CHECK (StockQuantityProduct >= 0),
    Category_id INT NOT NULL CONSTRAINT FK_Products_Category FOREIGN KEY (Category_id) REFERENCES Categories(Category_id),
    Brand_id INT NOT NULL CONSTRAINT FK_Products_Brand FOREIGN KEY (Brand_id) REFERENCES Brands(Brand_id),
    NamePostProduct NVARCHAR(50) NOT NULL CONSTRAINT check_NamePostProduct CHECK (NamePostProduct LIKE '[А-яA-z]%') 
   
);

CREATE TABLE Orders
(
    Order_id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    DateOrder DATETIME NOT NULL DEFAULT GETDATE(),
    DateOfReceiptOrder DATE NOT NULL,
    Customer_id INT NOT NULL CONSTRAINT FK_Orders_Customer FOREIGN KEY (Customer_id) REFERENCES Customers(Customer_id),
    QuantityOrder INT NOT NULL CONSTRAINT check_QuantityOrder CHECK (QuantityOrder >= 1),
    Product_id INT NOT NULL CONSTRAINT FK_Orders_Product FOREIGN KEY (Product_id) REFERENCES Products(Product_id),
    AdressOrder NVARCHAR(50)
);

INSERT INTO Postachalnik (NamePostach, PhonePostach, AdressPostach, EmailPostach, CityPostach, CountryPostach)
VALUES 
('Beauty Supplies Co', '(044)1234567', 'вул. Космічна, 10', 'beauty.supplies@gmail.com', 'м. Київ', 'Україна'),
('European Essential', '(050)9876543', 'вул. Європейська, 22', 'essentials.eu@gmail.com', 'м. Львів', 'Польща'),
('Asia Charm', '(067)5554433', 'вул. Східна, 5', 'asia.charm@gmail.com', 'м. Одеса', 'Південна Корея');

INSERT INTO ProductRatings (Product_id, Customer_id, RatingValue, ReviewText)
VALUES 
(1, 1, 5, 'Чудова сироватка!'),
(1, 2, 4, 'Гарно зволожує, але дорого.'),
(2, 1, 5, 'Найкраща помада у світі!'),
(3, 3, 3, 'Звичайний шампунь, нічого особливого.');


INSERT INTO Categories (NameCategory, DescriptionCategory)
VALUES
('Догляд за шкірою', 'Креми, сироватки, маски'),
('Декоративна косметика', 'Тіні, помади, туші'),
('Для волосся', 'Шампуні, бальзами, олійки'),
('Парфумерія', 'Одеколони, парфуми, спреї');

INSERT INTO Brands (NameBrand, CountryBrand)
VALUES
('HydraGlow', 'Франція'),
('ChicLook', 'Італія'),
('EcoClean', 'США');

INSERT INTO Products (NameProduct, DescriptionProduct, PriceProduct, StockQuantityProduct, Category_id, Brand_id, NamePostProduct)
VALUES
('Сироватка Гіалурон', 'Зволожуюча сироватка для обличчя', 950.00, 50, 1, 1, 'Beauty Supplies Co'),
('Помада Red Velvet', 'Матова червона помада', 450.00, 120, 2, 2, 'European Essential'),
('Шампунь Кокос', 'Натуральний шампунь для об''єму', 320.50, 80, 3, 3, 'Asia Charm'),
('Парфуми "Ніжність"', 'Легкий квітковий аромат', 1500.00, 30, 4, 1, 'Beauty Supplies Co'),
('Крем нічний', 'Живильний крем для обличчя', 800, 40, 5, 1, 'Beauty Supplies Co'), 
('Туш Volume', 'Туш для об''єму вій', 350, 90, 6, 2, 'European Essential'), 
('Бальзам для волосся', 'Відновлюючий бальзам', 270, 60, 7, 3, 'Asia Charm'),
('Парфуми Fresh', 'Свіжий аромат', 1200, 25, 8, 1, 'Beauty Supplies Co'),
('Маска для обличчя', 'Очищуюча маска', 500, 70, 9, 3, 'Asia Charm'),
('Помада Nude', 'Нюдова помада', 420, 100, 10, 2, 'European Essential');

INSERT INTO Customers (FNameCustomer, SNameCustomer, EmailCustomer, PhoneCustomer, AdressCustomer)
VALUES
('Олена', 'Коваль', 'olena.koval@gmail.com', '(097)1112233', 'вул. Вишнева, 15'),
('Максим', 'Соколов', 'maxym.sokolov@gmail.com', '(063)4445566', 'просп. Перемоги, 5'),
('Ірина', 'Лисенко', 'iryna.lysenko@gmail.com', '(050)7778899', 'пл. Свободи, 1');

INSERT INTO Orders (Customer_id, QuantityOrder, Product_id, DateOfReceiptOrder, AdressOrder)
VALUES
(1, 2, 1, '2025-11-20', 'Київ, вул. Вишнева, 15'), 
(2, 1, 2, '2025-11-21', 'Київ, просп. Перемоги, 5'), 
(3, 3, 3, '2025-11-22', 'Львів, пл. Свободи, 1'); 