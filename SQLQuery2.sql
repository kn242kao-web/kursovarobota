USE cosmetics_store;
UPDATE Products SET ImagePath = NULL;

UPDATE Products 
SET ImagePath = 'https://poplook.com.ua/image/cache/catalog/Skin1004/insrwqesjoob-200x200.jpg' 
WHERE NameProduct = 'Сироватка Гіалурон';

-- 2. Помада Red Velvet
UPDATE Products 
SET ImagePath = 'https://pimg.eur.marykaycdn.com/HeroZoom/10000/952409-UNL-GB-GelSemiMatte-Lip-Soldier-RED-STILETTO.jpg' 
WHERE NameProduct = 'Помада Red Velvet';

-- 3. Шампунь Кокос
UPDATE Products 
SET ImagePath = 'https://pwa-api.eva.ua/img/512/512/resize/5/1/517271_1_1743073456.jpg' 
WHERE NameProduct = 'Шампунь Кокос';

-- 4. Парфуми "Ніжність"
UPDATE Products 
SET ImagePath = 'https://pwa-api.eva.ua/img/512/512/resize/4/5/459884_1_1765539070.jpg' 
WHERE NameProduct = 'Парфуми "Ніжність"';

-- 5. Крем нічний
UPDATE Products 
SET ImagePath = 'https://pwa-api.eva.ua/img/1024/1024/resize/5/9/592768_1_1714635071.jpg' 
WHERE NameProduct = 'Крем нічний';

-- 6. Туш Volume
UPDATE Products 
SET ImagePath = 'https://pwa-api.eva.ua/img/512/512/resize/4/0/401924_1_1773601141.jpg' 
WHERE NameProduct = 'Туш Volume';

-- 7. Бальзам для волосся
UPDATE Products 
SET ImagePath = 'https://pwa-api.eva.ua/img/1024/1024/resize/4/2/422782_1_1717066501.jpg' 
WHERE NameProduct = 'Бальзам для волосся';

-- 8. Парфуми Fresh
UPDATE Products 
SET ImagePath = 'https://pwa-api.eva.ua/img/1024/1024/resize/5/1/510252_1_1738159324.jpg' 
WHERE NameProduct = 'Парфуми Fresh';

-- 9. Маска для обличчя
UPDATE Products 
SET ImagePath = 'https://pwa-api.eva.ua/img/512/512/resize/7/9/799620_1_1739174532.jpg' 
WHERE NameProduct = 'Маска для обличчя';

-- 10. Помада Nude
UPDATE Products 
SET ImagePath = 'https://pwa-api.eva.ua/img/1024/1024/resize/5/4/547003_1_1771673953.jpg' 
WHERE NameProduct = 'Помада Nude';

SELECT 
    CAST(DateOrder AS DATE) AS SalesDate,
    COUNT(Order_id) AS TotalOrders, 
    SUM(QuantityOrder * PriceProduct) AS DailyRevenue 
FROM Orders 
JOIN Products ON Orders.Product_id = Products.Product_id
WHERE DateOrder BETWEEN @StartDate AND @EndDate 
GROUP BY CAST(DateOrder AS DATE) 
ORDER BY SalesDate;

UPDATE Products 
SET StockQuantityProduct = StockQuantityProduct - @qty 
WHERE Product_id = @prod;


