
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

/*. Tabla USERS
Propósito: Almacena la información básica de los usuarios registrados.
Campos:

user_id: Clave primaria autoincremental (IDENTITY).

name: Nombre del usuario, no nulo.

email: Correo electrónico único y no nulo.

password: Contraseña del usuario, no nula.

phone: Teléfono, opcional.

created_at: Fecha de registro, por defecto la fecha actual del sistema.

status: Estado del usuario (ej. 'active', 'inactive'), opcional.

Relaciones: Es referenciada por tablas como user_address, cart, reviews y wishlist mediante claves foráneas con ON DELETE CASCADE.

2. Tabla CATEGORIES
Propósito: Clasifica los productos en categorías.
Campos:

category_id: Clave primaria autoincremental.

name: Nombre de la categoría, no nulo.

description: Descripción breve, opcional.

Relaciones: Referenciada por la tabla products (campo category_id).

3. Tabla BRANDS
Propósito: Almacena las marcas de los productos.
Campos:

brand_id: Clave primaria autoincremental.

name: Nombre de la marca, no nulo.

logo_url: URL del logotipo, opcional.

created_at: Fecha de creación, por defecto la fecha actual.

Relaciones: Referenciada por la tabla products (campo brand_id).

4. Tabla PRODUCTS
Propósito: Define los productos principales del catálogo.
Campos:

product_id: Clave primaria autoincremental.

name: Nombre del producto, no nulo.

description: Descripción extensa, opcional.

price: Precio base, no nulo.

category_id: Referencia a categories (puede ser nulo).

brand_id: Referencia a brands (puede ser nulo).

created_at: Fecha de creación, por defecto actual.

status: Estado del producto (ej. 'active'), opcional.

Relaciones: Claves foráneas a categories y brands. Es referenciado por product_variants, product_images, reviews y wishlist.

5. Tabla PRODUCT_VARIANTS
Propósito: Maneja las variantes de un producto (talla, color, stock específico).
Campos:

variant_id: Clave primaria autoincremental.

size: Talla, opcional.

color: Color, opcional.

stock: Cantidad disponible, no nulo, valor por defecto 0.

price: Precio de la variante (puede diferir del precio base del producto), opcional.

status: Estado de la variante, opcional.

product_id: Referencia al producto padre, no nulo.

Relaciones: Clave foránea a products con ON DELETE CASCADE. Es referenciado por cart_items, order_details y otros.

6. Tabla PRODUCT_IMAGES
Propósito: Almacena las rutas de las imágenes asociadas a cada producto.
Campos:

image_id: Clave primaria autoincremental.

image_url: URL de la imagen, no nulo.

product_id: Referencia al producto, no nulo.

Relaciones: Clave foránea a products con ON DELETE CASCADE.

7. Tabla USER_ADDRESS
Propósito: Guarda direcciones de envío asociadas a los usuarios.
Campos:

address_id: Clave primaria autoincremental.

street: Calle, no nulo.

city: Ciudad, no nulo.

zip_code: Código postal, opcional.

country: País, no nulo.

user_id: Referencia al usuario, no nulo.

Relaciones: Clave foránea a users con ON DELETE CASCADE. Es referenciada por la tabla orders (campo address_id) y por order_shipping_address (indirectamente).

8. Tabla CART
Propósito: Representa el carrito de compras de un usuario.
Campos:

cart_id: Clave primaria autoincremental.

created_at: Fecha de creación, por defecto actual.

user_id: Referencia al usuario, no nulo.

Relaciones: Clave foránea a users con ON DELETE CASCADE. Es referenciada por cart_items.

9. Tabla CART_ITEMS
Propósito: Detalla los productos agregados a un carrito.
Campos:

cart_item_id: Clave primaria autoincremental.

cart_id: Referencia al carrito, no nulo.

quantity: Cantidad del producto, por defecto 1.

variant_id: Referencia a la variante del producto, no nulo.

Relaciones: Claves foráneas a cart (con ON DELETE CASCADE) y a product_variants.

10. Tabla ORDERS
Propósito: Registra las órdenes de compra realizadas.
Campos:

order_id: Clave primaria autoincremental.

order_date: Fecha de la orden, por defecto actual.

total: Monto total de la orden, no nulo.

status: Estado de la orden (ej. 'pending', 'completed'), opcional.

address_id: Referencia a una dirección de usuario (puede ser nulo si la dirección se guarda en otra tabla).

Relaciones: Clave foránea a user_address. Es referenciada por order_details, order_shipping_address, payments y shipments.

11. Tabla ORDER_DETAILS
Propósito: Detalla los productos comprados en cada orden.
Campos:

order_detail_id: Clave primaria autoincremental.

quantity: Cantidad comprada, no nulo.

price: Precio unitario al momento de la compra, no nulo.

order_id: Referencia a la orden, no nulo.

variant_id: Referencia a la variante comprada, no nulo.

Relaciones: Claves foráneas a orders (con ON DELETE CASCADE) y a product_variants.

12. Tabla ORDER_SHIPPING_ADDRESS
Propósito: Almacena la dirección de envío específica de una orden (útil si el usuario usó una dirección diferente a las registradas).
Campos:

shipping_address_id: Clave primaria autoincremental.

address_line: Línea de dirección, no nulo.

city: Ciudad, no nulo.

country: País, no nulo.

zip_code: Código postal, opcional.

order_id: Referencia a la orden, no nulo.

Relaciones: Clave foránea a orders con ON DELETE CASCADE.

13. Tabla PAYMENTS
Propósito: Registra los pagos asociados a cada orden.
Campos:

payment_id: Clave primaria autoincremental.

payment_date: Fecha del pago, por defecto actual.

amount: Monto pagado, no nulo.

payment_method: Método de pago (ej. 'credit_card'), opcional.

status: Estado del pago (ej. 'approved'), opcional.

order_id: Referencia a la orden, no nulo.

Relaciones: Clave foránea a orders con ON DELETE CASCADE.

14. Tabla SHIPMENTS
Propósito: Gestiona el envío de las órdenes.
Campos:

shipment_id: Clave primaria autoincremental.

shipment_date: Fecha de envío, opcional.

status: Estado del envío (ej. 'shipped'), opcional.

tracking_number: Número de seguimiento, opcional.

order_id: Referencia a la orden, no nulo.

Relaciones: Clave foránea a orders con ON DELETE CASCADE.

15. Tabla REVIEWS
Propósito: Almacena reseñas y calificaciones que los usuarios dejan sobre los productos.
Campos:

review_id: Clave primaria autoincremental.

rating: Calificación numérica (generalmente de 1 a 5), no nulo.

comment: Comentario de texto, opcional.

review_date: Fecha de la reseña, por defecto actual.

user_id: Referencia al usuario, no nulo.

product_id: Referencia al producto, no nulo.

Relaciones: Claves foráneas a users y products, ambas con ON DELETE CASCADE.

16. Tabla WISHLIST
Propósito: Lista de deseos de los usuarios (productos que les interesan).
Campos:

wishlist_id: Clave primaria autoincremental.

created_at: Fecha de adición, por defecto actual.

user_id: Referencia al usuario, no nulo.

product_id: Referencia al producto, no nulo.

Relaciones: Claves foráneas a users y products, ambas con ON DELETE CASCADE.

Consideraciones generales del esquema
Claves primarias: Se utiliza IDENTITY(1,1) para generar valores únicos automáticamente.

Integridad referencial: Las claves foráneas garantizan la consistencia entre tablas. En varios casos se usa ON DELETE CASCADE para eliminar automáticamente registros dependientes.

Normalización: El diseño evita redundancias al separar entidades como productos, variantes, direcciones, etc.

Compatibilidad: El script está escrito para SQL Server (uso de IDENTITY, GO, VARCHAR(MAX), etc.).

*/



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

-- Insertar registros en wishlist para usuarios y productos existentes
-- Genera combinaciones aleatorias sin repetir (usando NOT EXISTS)
INSERT INTO wishlist (created_at, user_id, product_id)
SELECT 
    DATEADD(day, -ABS(CHECKSUM(NEWID())) % 90, GETDATE()) AS created_at,  -- fecha aleatoria últimos 90 días
    u.user_id,
    p.product_id
FROM users u
CROSS JOIN products p
WHERE u.user_id <= (SELECT COUNT(*) FROM users)   -- todos los usuarios
  AND p.product_id <= (SELECT COUNT(*) FROM products) -- todos los productos
  AND NOT EXISTS (
      SELECT 1 FROM wishlist w 
      WHERE w.user_id = u.user_id AND w.product_id = p.product_id
  )
ORDER BY NEWID()
OFFSET 0 ROWS FETCH NEXT 200 ROWS ONLY;   -- limitar a 200 registros (evita duplicados)

-- Insertar reseñas de ejemplo (para los primeros 50 productos, usuario 1)
INSERT INTO reviews (rating, comment, review_date, user_id, product_id)
SELECT 
    ABS(CHECKSUM(NEWID())) % 5 + 1,                     -- rating 1-5
    'Comentario de prueba para producto ' + CAST(p.product_id AS VARCHAR),
    DATEADD(day, -ABS(CHECKSUM(NEWID())) % 30, GETDATE()), -- fecha aleatoria últimos 30 días
    1,                                                  -- usuario con ID 1
    p.product_id
FROM products p
WHERE p.product_id <= 50;       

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
-- Insertar algunos registros en wishlist
INSERT INTO wishlist (created_at, user_id, product_id)
SELECT 
    GETDATE(),
    u.user_id,
    p.product_id
FROM users u
CROSS JOIN products p
WHERE u.user_id <= 10 AND p.product_id <= 20            -- 10 usuarios, 20 productos = 200 registros
ORDER BY NEWID()
OFFSET 0 ROWS FETCH NEXT 100 ROWS ONLY;  

-- Insertar carritos para usuarios 1 al 10
INSERT INTO cart (created_at, user_id)
SELECT GETDATE(), user_id
FROM users
WHERE user_id <= 10;

-- Insertar items en los carritos (opcional)
INSERT INTO cart_items (cart_id, quantity, variant_id)
SELECT 
    c.cart_id,
    ABS(CHECKSUM(NEWID())) % 3 + 1,  -- cantidad 1-3
    (SELECT TOP 1 variant_id FROM product_variants ORDER BY NEWID())
FROM cart c
CROSS JOIN (SELECT TOP 1 1 FROM sys.objects) t;  -- esto inserta 1 item por carrito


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
-- Insertar 50 carritos para usuarios aleatorios (sin repetir usuario)
INSERT INTO cart (created_at, user_id)
SELECT 
    DATEADD(day, -ABS(CHECKSUM(NEWID())) % 30, GETDATE()) AS created_at,
    u.user_id
FROM users u
WHERE u.user_id IN (
    SELECT TOP 50 user_id FROM users ORDER BY NEWID()
);
-- Insertar 100 órdenes con fechas variadas
INSERT INTO orders (order_date, total, status, address_id)
SELECT
    DATEADD(day, -ABS(CHECKSUM(NEWID())) % 365, GETDATE()) AS order_date,
    RAND(CHECKSUM(NEWID())) * 1450 + 50 AS total,
    'completed' AS status,
    NULL AS address_id
FROM (SELECT TOP 100 ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
      FROM sys.objects a CROSS JOIN sys.objects b) o;

/*1.. CATEGORIES (10 registros)
Se insertan 10 categorías de productos directamente, con su nombre y descripción. Son datos fijos que representan las áreas principales de la tienda (Electrónica, Ropa, Zapatos, etc.).

2. BRANDS (15 registros)
Se insertan 15 marcas reconocidas, cada una con su nombre y una URL de logotipo (ej. nike.png). También son datos fijos.

3. USERS (100 usuarios)
Mediante un bucle WHILE se crean 100 usuarios.

name: User 1, User 2, …

email: user1@mail.com, …

password: fijo password123 (solo para pruebas)

phone: 8090001, 8090002, …

status: todos 'active'

created_at: se usa el valor por defecto (fecha actual).

4. PRODUCTS (120 productos)
Bucle WHILE que genera 120 productos.

name: Product 1, Product 2, …

description: fija 'Product description'.

price: aleatorio entre 10 y 510 (RAND()*500 + 10).

category_id: se selecciona una categoría aleatoria de las existentes usando TOP 1 ... ORDER BY NEWID().

brand_id: se selecciona una marca aleatoria de forma similar.

status: 'active'.

5. PRODUCT_VARIANTS (200 variantes)
Bucle WHILE para crear 200 variantes (tallas, colores, stock).

size: asignado cíclicamente según @v % 3: M, L o S.

color: asignado cíclicamente según @v % 4: Black, White, Blue o Red.

stock: valor aleatorio entre 1 y 50 (ABS(CHECKSUM(NEWID())) % 50 + 1).

price: aleatorio entre 10 y 510.

status: 'active'.

product_id: se vincula a un producto aleatorio (cada variante pertenece a un producto distinto aleatorio).

6. WISHLIST (primera inserción)
Genera 200 registros de lista de deseos combinando todos los usuarios y productos existentes, pero evitando duplicados (NOT EXISTS).

created_at: fecha aleatoria en los últimos 90 días.

user_id y product_id: se cruzan todos los usuarios y productos, limitando a 200 registros con FETCH NEXT 200 ROWS ONLY.

El ORDER BY NEWID() garantiza aleatoriedad.

7. REVIEWS
Se insertan reseñas para los primeros 50 productos, todas del usuario con user_id = 1.

rating: aleatorio entre 1 y 5.

comment: mensaje genérico que incluye el ID del producto.

review_date: fecha aleatoria en los últimos 30 días.

8. ORDERS (primera inserción con WHILE)
Bucle WHILE que crea 150 órdenes.

total: aleatorio entre 50 y 1050 (RAND()*1000 + 50).

status: 'completed'.

address_id: NULL (no se asigna dirección en esta inserción).

order_date: se usa el valor por defecto (fecha actual).

9. WISHLIST (segunda inserción)
Segundo bloque que agrega 100 registros adicionales a la wishlist, esta vez combinando solo los primeros 10 usuarios con los primeros 20 productos.

created_at: fecha actual.

Se limita a 100 registros con FETCH NEXT 100 ROWS ONLY.

10. CART (carritos para usuarios 1 a 10)
Inserta 10 carritos, uno por cada usuario del 1 al 10.

created_at: fecha actual.

user_id: los primeros 10 usuarios.

11. CART_ITEMS (un item por carrito)
Para cada carrito insertado, se agrega un item:

quantity: aleatorio entre 1 y 3.

variant_id: se selecciona una variante aleatoria de la tabla product_variants.
El CROSS JOIN (SELECT TOP 1 1 FROM sys.objects) t fuerza una sola inserción por carrito.

12. ORDER_DETAILS (300 detalles)
Bucle WHILE que genera 300 registros de detalle de órdenes.

quantity: aleatorio entre 1 y 5.

price: aleatorio entre 10 y 510.

order_id: se selecciona una orden aleatoria de las existentes.

variant_id: se selecciona una variante aleatoria.

13. CART (segunda inserción)
Se insertan 50 carritos adicionales para usuarios aleatorios (sin repetir usuario).

created_at: fecha aleatoria en los últimos 30 días.

user_id: se toman 50 usuarios distintos de manera aleatoria.

14. ORDERS (segunda inserción con fechas variadas)
Inserta 100 órdenes adicionales usando una consulta que genera números consecutivos.

order_date: fecha aleatoria en los últimos 365 días.

total: aleatorio entre 50 y 1500 (RAND(CHECKSUM(NEWID())) * 1450 + 50).

status: 'completed'.

address_id: NULL.
Este método evita el bucle y usa TOP 100 sobre una subconsulta que genera 100 filas mediante ROW_NUMBER() sobre una combinación de sys.objects.

Resumen
Todas estas inserciones tienen como objetivo poblar la base de datos con datos realistas y voluminosos (cientos de usuarios, productos, variantes, órdenes, etc.) para poder probar consultas avanzadas, vistas, procedimientos y triggers. Se utilizan técnicas como:

Bucles WHILE para generar registros en masa.

Funciones como RAND(), NEWID(), CHECKSUM() para aleatoriedad.

Subconsultas con TOP 1 ORDER BY NEWID() para seleccionar valores aleatorios de tablas relacionadas.

CASE para asignar valores cíclicos (tallas, colores).

DATEADD para crear fechas dinámicas.

Todo el script está escrito para SQL Server y asume que las tablas ya existen con la estructura definida previamente.*/

- =========================
-- CONSULTAS AVANZADAS
-- =========================

-- 1. PRODUCTOS CON POCO STOCK
-- =========================================
SELECT p.name AS producto,
       pv.stock
FROM product_variants pv
JOIN products p ON pv.product_id = p.product_id
WHERE pv.stock < 5
ORDER BY pv.stock ASC;

-- 2. TOTAL DE VENTAS
-- =========================================
SELECT SUM(total) AS total_ventas
FROM orders;

-- 3. VENTAS POR MES
-- =========================================
SELECT 
    YEAR(order_date) AS año,
    MONTH(order_date) AS mes,
    SUM(total) AS total_ventas
FROM orders
WHERE order_date IS NOT NULL
GROUP BY YEAR(order_date), MONTH(order_date)
ORDER BY año, mes;
-- 4. PROMEDIO DE REVIEWS
-- =========================================
SELECT p.name AS producto,
       AVG(r.rating) AS promedio_rating
FROM reviews r
JOIN products p ON r.product_id = p.product_id
GROUP BY p.name
ORDER BY promedio_rating DESC;

-- 5. LISTAR PRODUCTOS CON SU CATEGORÍA Y MARCA
-- =========================================
SELECT p.product_id,
       p.name AS producto,
       c.name AS categoria,
       b.name AS marca,
       p.price
FROM products p
LEFT JOIN categories c ON p.category_id = c.category_id
LEFT JOIN brands b ON p.brand_id = b.brand_id;

-- 6. USUARIOS CON CARRITO
-- =========================================
SELECT u.name,
       u.email,
       c.cart_id,
       c.created_at
FROM users u
JOIN cart c ON u.user_id = c.user_id;

-- 7. PRODUCTOS CON CATEGORÍA Y MARCA (VERSIÓN SIMPLIFICADA)
-- =========================================
SELECT p.name AS product_name,
       p.price,
       c.name AS category,
       b.name AS brand
FROM products p
JOIN categories c ON p.category_id = c.category_id
JOIN brands b ON p.brand_id = b.brand_id;

-- 8. CONTEO PRODUCTOS POR CATEGORÍA
-- =========================================
SELECT c.name AS category,
       COUNT(p.product_id) AS total_products
FROM categories c
LEFT JOIN products p ON c.category_id = p.category_id
GROUP BY c.name;

-- 9. CONTEO RESEÑAS POR PRODUCTO
-- =========================================
SELECT p.name AS product_name,
       COUNT(r.review_id) AS total_reviews
FROM products p
LEFT JOIN reviews r ON p.product_id = r.product_id
GROUP BY p.name
ORDER BY total_reviews DESC;

-- 10. LISTA DE WISHLIST USUARIOS
-- =========================================
SELECT u.name,
       p.name AS product_name,
       w.created_at
FROM wishlist w
JOIN users u ON w.user_id = u.user_id
JOIN products p ON w.product_id = p.product_id;

/*1. Productos con poco stock
Identifica qué productos tienen variantes con inventario bajo (menos de 5 unidades). Relaciona la tabla de variantes con la de productos para mostrar el nombre del producto junto con la cantidad disponible. Se ordena de menor a mayor stock, ayudando a priorizar reabastecimiento.

2. Total de ventas
Calcula la suma de todos los montos registrados en la tabla de órdenes, entregando un único valor que representa los ingresos totales obtenidos hasta el momento.

3. Ventas por mes
Agrupa las órdenes por año y mes, sumando el total de cada período. Filtra fechas nulas y ordena cronológicamente. Permite visualizar la evolución de las ventas a lo largo del tiempo y detectar tendencias estacionales.

4. Promedio de reseñas por producto
Obtiene la calificación promedio (de 1 a 5) de cada producto basándose en las reseñas de los usuarios. Se ordena de mayor a menor promedio, destacando los productos mejor valorados.

5. Listar productos con categoría y marca
Muestra todos los productos, incluyendo el nombre de la categoría y la marca a la que pertenecen. Usa uniones izquierdas para no excluir aquellos que aún no tienen categoría o marca asignada.

6. Usuarios con carrito
Lista los usuarios que tienen al menos un carrito de compras creado, mostrando su nombre, correo, identificador del carrito y fecha de creación. Útil para conocer qué usuarios han iniciado el proceso de compra.

7. Productos con categoría y marca (versión simplificada)
Similar a la consulta 5, pero solo incluye productos que tienen tanto categoría como marca (unión interna). Proporciona un catálogo completo de productos ya clasificados.

8. Conteo de productos por categoría
Cuenta cuántos productos pertenecen a cada categoría, incluyendo aquellas que no tienen productos (aparecen con cero). Ofrece una visión de la distribución del catálogo.

9. Conteo de reseñas por producto
Determina el número de reseñas que ha recibido cada producto. Los productos sin reseñas aparecen con cero, y se ordenan de mayor a menor cantidad, identificando los productos con mayor interacción de los usuarios.

10. Lista de wishlist de usuarios
Muestra qué usuarios han agregado qué productos a su lista de deseos, junto con la fecha en que lo hicieron. Combina información de usuarios, productos y la tabla de lista de deseos para analizar intereses no concretados en compra.

Estas consultas permiten extraer información clave para la gestión del e-commerce: control de inventario, análisis de ventas, evaluación de productos y comportamiento de los usuarios.

*/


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

/*Vistas y procedimientos redundantes
sp_stock_bajo duplica la lógica de la vista v_stock_bajo. Podrías eliminar el procedimiento y usar directamente la vista.

sp_total_ventas es una simple suma que podrías obtener con un SELECT normal. Si quieres un procedimiento, está bien, pero no aporta mucho valor.

sp_productos_mas_vendidos no tiene parámetro de límite. Considera agregar @top INT = 10 como en versiones anteriores para hacerlo más flexible.

Triggers con posibles conflictos
TR_OrderStockControl y TR_UpdateOrderTotal son ambos AFTER INSERT en order_details. El orden de ejecución no está garantizado. Si TR_UpdateOrderTotal se ejecuta primero, podría actualizar el total de la orden incluso si luego TR_OrderStockControl hace rollback. Aunque el rollback deshará todo, es más limpio combinarlos en un solo trigger o usar INSTEAD OF INSERT.

TR_UpdateOrderTotal usa un UPDATE que puede actualizar la misma orden múltiples veces si se insertan varios detalles a la vez. En SQL Server, un UPDATE con JOIN actualiza la fila destino una vez por cada fila coincidente en la fuente, lo que puede causar acumulación incorrecta si no se usa una suma agregada. Te sugiero reemplazarlo por:

sql
UPDATE o
SET total = o.total + sub.total
FROM orders o
INNER JOIN (
    SELECT i.order_id, SUM(i.quantity * pv.price) AS total
    FROM inserted i
    JOIN product_variants pv ON i.variant_id = pv.variant_id
    GROUP BY i.order_id
) sub ON o.order_id = sub.order_id
TR_OrderStockControl solo verifica stock después del insert, pero no descuenta automáticamente el stock (lo hace otro trigger que no está en tu código). Si no hay otro mecanismo, el stock no se reduciría al hacer el pedido. En tu diseño anterior tenías un UPDATE de stock dentro del procedimiento sp_checkout. Si dependes del trigger para el descuento, deberías añadirlo ahí.

Funciones y auditoría
Las funciones están bien.

La tabla stock_audit y su trigger funcionan correctamente, pero recuerda que el trigger se ejecutará en cualquier actualización de product_variants, no solo por ventas. Si solo quieres auditar cambios por ventas, quizás deberías usar otro enfoque.

Recomendaciones finales
Unifica los triggers de order_details en uno solo que valide stock, descuente stock (si es necesario) y actualice el total de la orden.

Elimina procedimientos redundantes o conviértelos en vistas.

Asegúrate de que el stock se descuente en algún lugar (actualmente el trigger TR_OrderStockControl solo valida, no descuenta). Puedes agregar el descuento ahí mismo.

En general, el código está bien, solo requiere algunos ajustes para evitar comportamientos inesperados. Si deseas, puedo ayudarte a refinar los triggers y simplificar lo redundante.*/