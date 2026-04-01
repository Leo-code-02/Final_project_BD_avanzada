/*==============================================================*/
/* DATABASE: EECOMERCE                                          */
/* DESCRIPCIÓN: Base de datos para sistema de e-commerce        */
/*==============================================================*/

CREATE DATABASE eecomerce;
GO

USE eecomerce;
GO


/*==============================================================*/
/* TABLA: USERS                                                  */
/* DESCRIPCIÓN: Almacena los usuarios del sistema               */
/*==============================================================*/

CREATE TABLE dbo.users (
    user_id INT IDENTITY(1,1) PRIMARY KEY,
    name VARCHAR(45) NOT NULL,
    email VARCHAR(45) NOT NULL UNIQUE,
    password VARCHAR(20) NOT NULL,
    phone VARCHAR(20) NULL,
    created_at DATETIME NOT NULL DEFAULT GETDATE(),
    status VARCHAR(45) NULL
);
GO


/*==============================================================*/
/* TABLA: CATEGORIES                                             */
/* DESCRIPCIÓN: Categorías de productos                          */
/*==============================================================*/

CREATE TABLE dbo.categories (
    category_id INT IDENTITY(1,1) PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    description VARCHAR(45) NULL
);
GO


/*==============================================================*/
/* TABLA: BRANDS                                                 */
/* DESCRIPCIÓN: Marcas de productos                              */
/*==============================================================*/

CREATE TABLE dbo.brands (
    brand_id INT IDENTITY(1,1) PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    logo_url VARCHAR(250) NULL,
    created_at DATETIME NOT NULL DEFAULT GETDATE()
);
GO


/*==============================================================*/
/* TABLA: PRODUCTS                                               */
/* DESCRIPCIÓN: Productos principales                            */
/*==============================================================*/

CREATE TABLE dbo.products (
    product_id INT IDENTITY(1,1) PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    description VARCHAR(MAX) NULL,
    price DECIMAL(10,2) NOT NULL,
    category_id INT NULL,
    brand_id INT NULL,
    created_at DATETIME NOT NULL DEFAULT GETDATE(),
    status VARCHAR(45) NULL,

    CONSTRAINT FK_products_category 
    FOREIGN KEY (category_id) 
    REFERENCES dbo.categories(category_id),

    CONSTRAINT FK_products_brand 
    FOREIGN KEY (brand_id) 
    REFERENCES dbo.brands(brand_id)
);
GO


/*==============================================================*/
/* TABLA: PRODUCT_VARIANTS                                       */
/* DESCRIPCIÓN: Variantes de productos (talla, color, stock)    */
/*==============================================================*/

CREATE TABLE dbo.product_variants (
    variant_id INT IDENTITY(1,1) PRIMARY KEY,
    size VARCHAR(100) NULL,
    color VARCHAR(100) NULL,
    stock INT NOT NULL DEFAULT 0,
    price DECIMAL(10,2) NULL,
    status VARCHAR(45) NULL,
    product_id INT NOT NULL,

    CONSTRAINT FK_product_variants_products 
    FOREIGN KEY (product_id) 
    REFERENCES dbo.products(product_id) 
    ON DELETE CASCADE
);
GO


/*==============================================================*/
/* TABLA: PRODUCT_IMAGES                                         */
/* DESCRIPCIÓN: Imágenes de productos                            */
/*==============================================================*/

CREATE TABLE dbo.product_images (
    image_id INT IDENTITY(1,1) PRIMARY KEY,
    image_url VARCHAR(250) NOT NULL,
    product_id INT NOT NULL,

    CONSTRAINT FK_product_images_products 
    FOREIGN KEY (product_id) 
    REFERENCES dbo.products(product_id) 
    ON DELETE CASCADE
);
GO


/*==============================================================*/
/* TABLA: USER_ADDRESS                                           */
/* DESCRIPCIÓN: Direcciones de usuario                           */
/*==============================================================*/

CREATE TABLE dbo.user_address (
    address_id INT IDENTITY(1,1) PRIMARY KEY,
    street VARCHAR(100) NOT NULL,
    city VARCHAR(100) NOT NULL,
    zip_code VARCHAR(10) NULL,
    country VARCHAR(45) NOT NULL,
    user_id INT NOT NULL,

    CONSTRAINT FK_user_address_users 
    FOREIGN KEY (user_id) 
    REFERENCES dbo.users(user_id) 
    ON DELETE CASCADE
);
GO


/*==============================================================*/
/* TABLA: CART                                                   */
/* DESCRIPCIÓN: Carrito de compras                               */
/*==============================================================*/

CREATE TABLE dbo.cart (
    cart_id INT IDENTITY(1,1) PRIMARY KEY,
    created_at DATETIME NOT NULL DEFAULT GETDATE(),
    user_id INT NOT NULL,

    CONSTRAINT FK_cart_users 
    FOREIGN KEY (user_id) 
    REFERENCES dbo.users(user_id) 
    ON DELETE CASCADE
);
GO


/*==============================================================*/
/* TABLA: CART_ITEMS                                             */
/* DESCRIPCIÓN: Items dentro del carrito                         */
/*==============================================================*/

CREATE TABLE dbo.cart_items (
    cart_item_id INT IDENTITY(1,1) PRIMARY KEY,
    cart_id INT NOT NULL,
    quantity INT NOT NULL DEFAULT 1,
    variant_id INT NOT NULL,

    CONSTRAINT FK_cart_items_cart 
    FOREIGN KEY (cart_id) 
    REFERENCES dbo.cart(cart_id) 
    ON DELETE CASCADE,

    CONSTRAINT FK_cart_items_variant 
    FOREIGN KEY (variant_id) 
    REFERENCES dbo.product_variants(variant_id)
);
GO


/*==============================================================*/
/* TABLA: ORDERS                                                 */
/* DESCRIPCIÓN: Órdenes de compra                                */
/*==============================================================*/

CREATE TABLE dbo.orders (
    order_id INT IDENTITY(1,1) PRIMARY KEY,
    order_date DATETIME NOT NULL DEFAULT GETDATE(),
    total DECIMAL(10,2) NOT NULL,
    status VARCHAR(45) NULL,
    address_id INT NULL,

    CONSTRAINT FK_orders_user_address 
    FOREIGN KEY (address_id) 
    REFERENCES dbo.user_address(address_id)
);
GO


/*==============================================================*/
/* TABLA: ORDER_DETAILS                                          */
/* DESCRIPCIÓN: Detalles de órdenes                              */
/*==============================================================*/

CREATE TABLE dbo.order_details (
    order_detail_id INT IDENTITY(1,1) PRIMARY KEY,
    quantity INT NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    order_id INT NOT NULL,
    variant_id INT NOT NULL,

    CONSTRAINT FK_order_details_orders 
    FOREIGN KEY (order_id) 
    REFERENCES dbo.orders(order_id) 
    ON DELETE CASCADE,

    CONSTRAINT FK_order_details_variant 
    FOREIGN KEY (variant_id) 
    REFERENCES dbo.product_variants(variant_id)
);
GO


/*==============================================================*/
/* TABLA: ORDER SHIPPING ADDRESS                                 */
/* DESCRIPCIÓN: Dirección de envío                               */
/*==============================================================*/

CREATE TABLE dbo.order_shipping_address (
    shipping_address_id INT IDENTITY(1,1) PRIMARY KEY,
    address_line VARCHAR(100) NOT NULL,
    city VARCHAR(45) NOT NULL,
    country VARCHAR(45) NOT NULL,
    zip_code VARCHAR(10) NULL,
    order_id INT NOT NULL,

    CONSTRAINT FK_shipping_orders 
    FOREIGN KEY (order_id) 
    REFERENCES dbo.orders(order_id) 
    ON DELETE CASCADE
);
GO


/*==============================================================*/
/* TABLA: PAYMENTS                                               */
/* DESCRIPCIÓN: Pagos                                            */
/*==============================================================*/

CREATE TABLE dbo.payments (
    payment_id INT IDENTITY(1,1) PRIMARY KEY,
    payment_date DATETIME NOT NULL DEFAULT GETDATE(),
    amount DECIMAL(10,2) NOT NULL,
    payment_method VARCHAR(45) NULL,
    status VARCHAR(45) NULL,
    order_id INT NOT NULL,

    CONSTRAINT FK_payments_orders 
    FOREIGN KEY (order_id) 
    REFERENCES dbo.orders(order_id) 
    ON DELETE CASCADE
);
GO


/*==============================================================*/
/* TABLA: SHIPMENTS                                              */
/* DESCRIPCIÓN: Envíos                                           */
/*==============================================================*/

CREATE TABLE dbo.shipments (
    shipment_id INT IDENTITY(1,1) PRIMARY KEY,
    shipment_date DATETIME NULL,
    status VARCHAR(45) NULL,
    tracking_number VARCHAR(100) NULL,
    order_id INT NOT NULL,

    CONSTRAINT FK_shipments_orders 
    FOREIGN KEY (order_id) 
    REFERENCES dbo.orders(order_id) 
    ON DELETE CASCADE
);
GO


/*==============================================================*/
/* TABLA: REVIEWS                                                */
/* DESCRIPCIÓN: Reseñas de productos                             */
/*==============================================================*/

CREATE TABLE dbo.reviews (
    review_id INT IDENTITY(1,1) PRIMARY KEY,
    rating INT NOT NULL,
    comment VARCHAR(MAX) NULL,
    review_date DATETIME NOT NULL DEFAULT GETDATE(),
    user_id INT NOT NULL,
    product_id INT NOT NULL,

    CONSTRAINT FK_reviews_users 
    FOREIGN KEY (user_id) 
    REFERENCES dbo.users(user_id) 
    ON DELETE CASCADE,

    CONSTRAINT FK_reviews_products 
    FOREIGN KEY (product_id) 
    REFERENCES dbo.products(product_id) 
    ON DELETE CASCADE
);
GO


/*==============================================================*/
/* TABLA: WISHLIST                                               */
/* DESCRIPCIÓN: Lista de deseos                                  */
/*==============================================================*/

CREATE TABLE dbo.wishlist (
    wishlist_id INT IDENTITY(1,1) PRIMARY KEY,
    created_at DATETIME NOT NULL DEFAULT GETDATE(),
    user_id INT NOT NULL,
    product_id INT NOT NULL,

    CONSTRAINT FK_wishlist_users 
    FOREIGN KEY (user_id) 
    REFERENCES dbo.users(user_id) 
    ON DELETE CASCADE,

    CONSTRAINT FK_wishlist_products 
    FOREIGN KEY (product_id) 
    REFERENCES dbo.products(product_id) 
    ON DELETE CASCADE
);
GO


/*==============================================================*/
/* INSERT CATEGORIES                                             */
/*==============================================================*/

INSERT INTO categories (name, description) VALUES
('Electronics','Electronic devices'),
('Clothing','Apparel and fashion'),
('Shoes','Footwear'),
('Home','Home products'),
('Sports','Sports equipment'),
('Books','Books and magazines'),
('Beauty','Beauty products'),
('Toys','Kids toys'),
('Automotive','Car accessories'),
('Accessories','General accessories');


/*==============================================================*/
/* INSERT BRANDS                                                 */
/*==============================================================*/

INSERT INTO brands (name, logo_url)
VALUES
('Nike','nike.png'),
('Adidas','adidas.png'),
('Samsung','samsung.png'),
('Apple','apple.png'),
('Sony','sony.png'),
('HP','hp.png'),
('Dell','dell.png'),
('Puma','puma.png'),
('Reebok','reebok.png'),
('Xiaomi','xiaomi.png'),
('Lenovo','lenovo.png'),
('Asus','asus.png'),
('LG','lg.png'),
('Microsoft','microsoft.png'),
('Under Armour','ua.png');



/*==============================================================*/
/* INSERT USERS                                                  */
/*==============================================================*/

DECLARE @i INT = 1

WHILE @i <= 100
BEGIN

INSERT INTO users (name,email,password,phone,status)
VALUES (
'User '+CAST(@i AS VARCHAR),
'user'+CAST(@i AS VARCHAR)+'@mail.com',
'password123',
'809000'+CAST(@i AS VARCHAR),
'active'
)

SET @i = @i + 1

END
GO


/*==============================================================*/
/* INSERT PRODUCTS                                               */
/*==============================================================*/

DECLARE @p INT = 1

WHILE @p <= 120
BEGIN

INSERT INTO products (name,description,price,category_id,brand_id,status)
VALUES (
'Product '+CAST(@p AS VARCHAR),
'Product description',
RAND()*500 + 10,
(SELECT TOP 1 category_id FROM categories ORDER BY NEWID()),
(SELECT TOP 1 brand_id FROM brands ORDER BY NEWID()),
'active'
)

SET @p = @p + 1

END
GO


/*==============================================================*/
/* INSERT PRODUCT VARIANTS                                       */
/*==============================================================*/

DECLARE @v INT = 1

WHILE @v <= 200
BEGIN

INSERT INTO product_variants (size,color,stock,price,status,product_id)
VALUES (
CASE WHEN @v % 3 = 0 THEN 'M'
WHEN @v % 3 = 1 THEN 'L'
ELSE 'S' END,

CASE WHEN @v % 4 = 0 THEN 'Black'
WHEN @v % 4 = 1 THEN 'White'
WHEN @v % 4 = 2 THEN 'Blue'
ELSE 'Red' END,

ABS(CHECKSUM(NEWID())) % 50 + 1,
RAND()*500 + 10,
'active',
(SELECT TOP 1 product_id FROM products ORDER BY NEWID())
)

SET @v = @v + 1

END
GO



/*==============================================================*/
/* INSERT ORDERS                                                 */
/*==============================================================*/

DECLARE @o INT = 1

WHILE @o <= 150
BEGIN

INSERT INTO orders (total,status,address_id)
VALUES (
RAND()*1000 + 50,
'completed',
NULL
)

SET @o = @o + 1

END
GO


/*==============================================================*/
/* INSERT ORDER DETAILS                                          */
/*==============================================================*/

DECLARE @od INT = 1

WHILE @od <= 300
BEGIN

INSERT INTO order_details (quantity,price,order_id,variant_id)
VALUES (
ABS(CHECKSUM(NEWID())) % 5 + 1,
RAND()*500 + 10,
(SELECT TOP 1 order_id FROM orders ORDER BY NEWID()),
(SELECT TOP 1 variant_id FROM product_variants ORDER BY NEWID())
)

SET @od = @od + 1

END
GO


/*==============================================================*/
/* INSERTS ADICIONALES                                          */
/*==============================================================*/

/*==============================================================*/
/* INSERT WISHLIST                                               */
/*==============================================================*/

INSERT INTO wishlist (created_at, user_id, product_id)
SELECT 
    DATEADD(day, -ABS(CHECKSUM(NEWID())) % 90, GETDATE()),
    u.user_id,
    p.product_id
FROM users u
CROSS JOIN products p
WHERE NOT EXISTS (
      SELECT 1 FROM wishlist w 
      WHERE w.user_id = u.user_id 
      AND w.product_id = p.product_id
)
ORDER BY NEWID()
OFFSET 0 ROWS FETCH NEXT 200 ROWS ONLY;



/*==============================================================*/
/* INSERT REVIEWS                                                */
/*==============================================================*/

INSERT INTO reviews (rating, comment, review_date, user_id, product_id)
SELECT 
    ABS(CHECKSUM(NEWID())) % 5 + 1,
    'Comentario de prueba producto ' + CAST(p.product_id AS VARCHAR),
    DATEADD(day, -ABS(CHECKSUM(NEWID())) % 30, GETDATE()),
    1,
    p.product_id
FROM products p
WHERE p.product_id <= 50;



/*==============================================================*/
/* INSERT CART                                                   */
/*==============================================================*/

INSERT INTO cart (created_at, user_id)
SELECT GETDATE(), user_id
FROM users
WHERE user_id <= 20;



/*==============================================================*/
/* INSERT CART ITEMS                                             */
/*==============================================================*/

INSERT INTO cart_items (cart_id, quantity, variant_id)
SELECT 
    c.cart_id,
    ABS(CHECKSUM(NEWID())) % 3 + 1,
    (SELECT TOP 1 variant_id FROM product_variants ORDER BY NEWID())
FROM cart c;




/*==============================================================*/
/* CONSULTAS AVANZADAS                                          */
/*==============================================================*/

/*==============================================================*/
/* PRODUCTOS CON POCO STOCK                                     */
/*==============================================================*/

SELECT 
    p.name AS producto,
    pv.stock
FROM product_variants pv
JOIN products p 
ON pv.product_id = p.product_id
WHERE pv.stock < 5
ORDER BY pv.stock ASC;



/*==============================================================*/
/* TOTAL DE VENTAS                                               */
/*==============================================================*/

SELECT 
    SUM(total) AS total_ventas
FROM orders;



/*==============================================================*/
/* VENTAS POR MES                                                */
/*==============================================================*/

SELECT 
    YEAR(order_date) AS año,
    MONTH(order_date) AS mes,
    SUM(total) AS total_ventas
FROM orders
GROUP BY YEAR(order_date), MONTH(order_date)
ORDER BY año, mes;



/*==============================================================*/
/* PROMEDIO DE REVIEWS POR PRODUCTO                              */
/*==============================================================*/

SELECT 
    p.name AS producto,
    AVG(r.rating) AS promedio_rating
FROM reviews r
JOIN products p 
ON r.product_id = p.product_id
GROUP BY p.name
ORDER BY promedio_rating DESC;



/*==============================================================*/
/* TOP PRODUCTOS MAS VENDIDOS                                   */
/*==============================================================*/

SELECT 
    p.name,
    SUM(od.quantity) AS total_vendido
FROM order_details od
JOIN product_variants pv 
ON od.variant_id = pv.variant_id
JOIN products p 
ON pv.product_id = p.product_id
GROUP BY p.name
ORDER BY total_vendido DESC;



/*==============================================================*/
/* VISTAS                                                       */
/*==============================================================*/

/*==============================================================*/
/* VISTA PRODUCTOS                                               */
/*==============================================================*/

GO
CREATE OR ALTER VIEW v_productos AS
SELECT 
    p.product_id,
    p.name,
    p.price,
    c.name AS categoria,
    b.name AS marca,
    ISNULL(SUM(pv.stock),0) AS stock
FROM products p
LEFT JOIN categories c 
ON p.category_id = c.category_id
LEFT JOIN brands b 
ON p.brand_id = b.brand_id
LEFT JOIN product_variants pv 
ON p.product_id = pv.product_id
GROUP BY 
p.product_id,
p.name,
p.price,
c.name,
b.name;
GO



/*==============================================================*/
/* VISTA STOCK BAJO                                              */
/*==============================================================*/

CREATE OR ALTER VIEW v_stock_bajo AS
SELECT 
    p.product_id,
    p.name,
    SUM(pv.stock) AS stock
FROM products p
JOIN product_variants pv 
ON p.product_id = pv.product_id
GROUP BY 
p.product_id,
p.name
HAVING SUM(pv.stock) < 10;
GO


/*==============================================================*/
/* PROCEDIMIENTOS ALMACENADOS                                   */
/*==============================================================*/

/*==============================================================*/
/* PROCEDIMIENTO: PRODUCTOS CON STOCK BAJO                      */
/*==============================================================*/

CREATE OR ALTER PROCEDURE sp_stock_bajo
AS
BEGIN

SELECT 
    p.product_id,
    p.name,
    SUM(pv.stock) AS stock
FROM products p
JOIN product_variants pv 
ON p.product_id = pv.product_id
GROUP BY 
p.product_id,
p.name
HAVING SUM(pv.stock) < 10

END
GO



/*==============================================================*/
/* PROCEDIMIENTO: TOTAL VENTAS                                  */
/*==============================================================*/

CREATE OR ALTER PROCEDURE sp_total_ventas
AS
BEGIN

SELECT 
SUM(total) AS total_ventas
FROM orders

END
GO



/*==============================================================*/
/* PROCEDIMIENTO: PRODUCTOS MAS VENDIDOS                        */
/*==============================================================*/

GO
CREATE OR ALTER PROCEDURE sp_productos_mas_vendidos
AS
BEGIN

SELECT 
    p.name,
    SUM(od.quantity) AS total_vendido
FROM order_details od
JOIN product_variants pv 
ON od.variant_id = pv.variant_id
JOIN products p 
ON pv.product_id = p.product_id
GROUP BY p.name
ORDER BY total_vendido DESC

END
GO



/*==============================================================*/
/* PRUEBAS DE PROCEDIMIENTOS                                    */
/*==============================================================*/

EXEC sp_stock_bajo
GO

EXEC sp_total_ventas
GO

EXEC sp_productos_mas_vendidos
GO





/*==============================================================*/
/* FUNCIONES                                                    */
/*==============================================================*/


/*==============================================================*/
/* FUNCION 1 GetProductAverageRating                            */
/*==============================================================*/

--Calcular promedio de calificaciones de un producto
CREATE OR ALTER FUNCTION GetProductAverageRating
(
    @ProductId INT
)
RETURNS DECIMAL(5,2)
AS
BEGIN
    DECLARE @AverageRating DECIMAL(5,2)

    SELECT 
        @AverageRating = AVG(CAST(r.rating AS DECIMAL(5,2)))
    FROM reviews r
    WHERE r.product_id = @ProductId

    RETURN ISNULL(@AverageRating, 0)
END
GO




/*==============================================================*/
/* FUNCION 2 GetProductReviewCount                              */
/*==============================================================*/

--Contar cantidad de reviews
CREATE OR ALTER FUNCTION GetProductReviewCount
(
    @ProductId INT
)
RETURNS INT
AS
BEGIN
    DECLARE @ReviewCount INT

    SELECT 
        @ReviewCount = COUNT(*)
    FROM reviews
    WHERE product_id = @ProductId

    RETURN ISNULL(@ReviewCount, 0)
END
GO


/*==============================================================*/
/* FUNCION 3 IsProductPopular                                   */
/*==============================================================*/

--Determinar si producto es popular
CREATE OR ALTER FUNCTION IsProductPopular
(
    @ProductId INT
)
RETURNS VARCHAR(20)
AS
BEGIN
    DECLARE @AvgRating DECIMAL(5,2)
    DECLARE @ReviewCount INT

    SELECT @AvgRating = dbo.GetProductAverageRating(@ProductId)
    SELECT @ReviewCount = dbo.GetProductReviewCount(@ProductId)

    IF (@AvgRating >= 4 AND @ReviewCount >= 10)
        RETURN 'Popular'

    RETURN 'Normal'
END
GO


/*==============================================================*/
/* TRIGGERS                                                     */
/*==============================================================*/


/*==============================================================*/
/* TRIGGERS 1 TR_ValidateReviewRating                           */
/*==============================================================*/

CREATE OR ALTER TRIGGER TR_ValidateReviewRating
ON reviews
AFTER INSERT, UPDATE
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM inserted
        WHERE rating < 1 OR rating > 5
    )
    BEGIN
        RAISERROR('Rating must be between 1 and 5',16,1)
        ROLLBACK TRANSACTION
    END
END
GO


/*==============================================================*/
/* TRIGGERS 2 TR_OrderStockControl                              */
/*==============================================================*/

CREATE OR ALTER TRIGGER TR_OrderStockControl
ON order_details
AFTER INSERT
AS
BEGIN
    -- Verificar stock suficiente
    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN product_variants pv 
            ON i.variant_id = pv.variant_id
        WHERE i.quantity > pv.stock
    )
    BEGIN
        RAISERROR('Insufficient stock',16,1)
        ROLLBACK TRANSACTION
        RETURN
    END

    -- Reducir stock
    UPDATE pv
    SET pv.stock = pv.stock - i.quantity
    FROM product_variants pv
    JOIN inserted i
        ON pv.variant_id = i.variant_id
END
GO


/*==============================================================*/
/* TABLA DE AUDITORIA (CONTEO)                                  */
/*==============================================================*/

IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'stock_audit')
BEGIN
    CREATE TABLE stock_audit (
        audit_id INT IDENTITY(1,1) PRIMARY KEY,
        variant_id INT NOT NULL,
        old_stock INT,
        new_stock INT,
        change_date DATETIME DEFAULT GETDATE(),

        CONSTRAINT FK_stock_audit_variant
        FOREIGN KEY (variant_id) 
        REFERENCES product_variants(variant_id)
    )
END
GO

/*==============================================================*/
/* TRIGGERS 3 TR_StockAudit                                     */
/*==============================================================*/

CREATE OR ALTER TRIGGER TR_StockAudit
ON product_variants
AFTER UPDATE
AS
BEGIN
    INSERT INTO stock_audit
    (
        variant_id,
        old_stock,
        new_stock,
        change_date
    )
    SELECT 
        d.variant_id,
        d.stock,
        i.stock,
        GETDATE()
    FROM inserted i
    JOIN deleted d 
        ON i.variant_id = d.variant_id
    WHERE i.stock <> d.stock
END
GO



/*==============================================================*/
/* TRIGGERS 4 TR_UpdateOrderTotal                               */
/*==============================================================*/

CREATE OR ALTER TRIGGER TR_UpdateOrderTotal
ON order_details
AFTER INSERT
AS
BEGIN

    UPDATE o
    SET o.total = o.total + 
    (
        i.quantity * pv.price
    )
    FROM orders o
    JOIN inserted i 
        ON o.order_id = i.order_id
    JOIN product_variants pv 
        ON i.variant_id = pv.variant_id

END
GO




