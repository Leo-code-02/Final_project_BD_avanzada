PRAGMA foreign_keys = ON;

-- USERS
CREATE TABLE users (
    user_id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    email TEXT NOT NULL UNIQUE,
    password TEXT NOT NULL,
    phone TEXT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    status TEXT
);

-- CATEGORIES
CREATE TABLE categories (
    category_id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    description TEXT
);

-- BRANDS
CREATE TABLE brands (
    brand_id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    logo_url TEXT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- PRODUCTS
CREATE TABLE products (
    product_id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    description TEXT,
    price REAL NOT NULL,
    category_id INTEGER,
    brand_id INTEGER,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    status TEXT,
    FOREIGN KEY (category_id) REFERENCES categories(category_id),
    FOREIGN KEY (brand_id) REFERENCES brands(brand_id)
);

-- PRODUCT_VARIANTS
CREATE TABLE product_variants (
    variant_id INTEGER PRIMARY KEY AUTOINCREMENT,
    size TEXT,
    color TEXT,
    stock INTEGER DEFAULT 0,
    price REAL,
    status TEXT,
    product_id INTEGER NOT NULL,
    FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE
);

-- PRODUCT_IMAGES
CREATE TABLE product_images (
    image_id INTEGER PRIMARY KEY AUTOINCREMENT,
    image_url TEXT NOT NULL,
    product_id INTEGER,
    FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE
);

-- USER_ADDRESS
CREATE TABLE user_address (
    address_id INTEGER PRIMARY KEY AUTOINCREMENT,
    street TEXT,
    city TEXT,
    zip_code TEXT,
    country TEXT,
    user_id INTEGER,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- CART
CREATE TABLE cart (
    cart_id INTEGER PRIMARY KEY AUTOINCREMENT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    user_id INTEGER,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- CART_ITEMS
CREATE TABLE cart_items (
    cart_item_id INTEGER PRIMARY KEY AUTOINCREMENT,
    cart_id INTEGER,
    quantity INTEGER DEFAULT 1,
    variant_id INTEGER,
    FOREIGN KEY (cart_id) REFERENCES cart(cart_id) ON DELETE CASCADE,
    FOREIGN KEY (variant_id) REFERENCES product_variants(variant_id)
);

-- ORDERS
CREATE TABLE orders (
    order_id INTEGER PRIMARY KEY AUTOINCREMENT,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    total REAL,
    status TEXT,
    address_id INTEGER,
    FOREIGN KEY (address_id) REFERENCES user_address(address_id)
);

-- ORDER_DETAILS
CREATE TABLE order_details (
    order_detail_id INTEGER PRIMARY KEY AUTOINCREMENT,
    quantity INTEGER,
    price REAL,
    order_id INTEGER,
    variant_id INTEGER,
    FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE,
    FOREIGN KEY (variant_id) REFERENCES product_variants(variant_id)
);

-- SHIPPING
CREATE TABLE order_shipping_address (
    shipping_address_id INTEGER PRIMARY KEY AUTOINCREMENT,
    address_line TEXT,
    city TEXT,
    country TEXT,
    zip_code TEXT,
    order_id INTEGER,
    FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE
);

-- PAYMENTS
CREATE TABLE payments (
    payment_id INTEGER PRIMARY KEY AUTOINCREMENT,
    payment_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    amount REAL,
    payment_method TEXT,
    status TEXT,
    order_id INTEGER,
    FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE
);

-- SHIPMENTS
CREATE TABLE shipments (
    shipment_id INTEGER PRIMARY KEY AUTOINCREMENT,
    shipment_date DATETIME,
    status TEXT,
    tracking_number TEXT,
    order_id INTEGER,
    FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE
);

-- REVIEWS
CREATE TABLE reviews (
    review_id INTEGER PRIMARY KEY AUTOINCREMENT,
    rating INTEGER,
    comment TEXT,
    review_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    user_id INTEGER,
    product_id INTEGER,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE
);

-- WISHLIST
CREATE TABLE wishlist (
    wishlist_id INTEGER PRIMARY KEY AUTOINCREMENT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    user_id INTEGER,
    product_id INTEGER,
    FOREIGN KEY (user_id) REFERENCES users(user_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- CATEGORIES
INSERT INTO categories (name, description) VALUES
('Electronics','Electronic devices'),
('Clothing','Apparel'),
('Shoes','Footwear');

-- BRANDS
INSERT INTO brands (name) VALUES
('Nike'), ('Adidas'), ('Samsung'), ('Apple');

-- USERS (ejemplo reducido porque SQLite no usa WHILE)
INSERT INTO users (name,email,password,status) VALUES
('User 1','user1@mail.com','123','active'),
('User 2','user2@mail.com','123','active'),
('User 3','user3@mail.com','123','active');

-- PRODUCTS
INSERT INTO products (name,price,category_id,brand_id,status) VALUES
('Laptop',500,1,3,'active'),
('Shoes',80,3,1,'active'),
('T-shirt',25,2,2,'active');

-- VARIANTS
INSERT INTO product_variants (size,color,stock,price,product_id) VALUES
('M','Black',10,500,1),
('L','White',5,80,2),
('S','Blue',20,25,3);

INSERT INTO orders (total, status)
VALUES (100, 'completed');

INSERT INTO order_details (quantity, price, order_id, variant_id)
VALUES (2, 500, 1, 1);

INSERT INTO products (name, price)
VALUES ('Test Product', 100);

INSERT INTO product_variants (stock, product_id)
VALUES (3, 1);
-- STOCK BAJO
SELECT p.name, pv.stock
FROM product_variants pv
JOIN products p ON pv.product_id = p.product_id
WHERE pv.stock < 5;

-- TOTAL VENTAS
SELECT SUM(total) FROM orders;

-- MAS VENDIDOS
SELECT p.name, SUM(od.quantity)
FROM order_details od
JOIN product_variants pv ON od.variant_id = pv.variant_id
JOIN products p ON pv.product_id = p.product_id
GROUP BY p.name;

CREATE VIEW v_productos AS
SELECT p.product_id, p.name, p.price,
       c.name AS categoria,
       b.name AS marca,
       IFNULL(SUM(pv.stock),0) AS stock
FROM products p
LEFT JOIN categories c ON p.category_id = c.category_id
LEFT JOIN brands b ON p.brand_id = b.brand_id
LEFT JOIN product_variants pv ON p.product_id = pv.product_id
GROUP BY p.product_id;

SELECT * FROM v_productos;

-- BORRAR TODO (para evitar conflictos)
DROP TRIGGER IF EXISTS TR_StockControl;
DELETE FROM order_details;
DELETE FROM orders;
DELETE FROM product_variants;
DELETE FROM products;

-- CREAR TRIGGER
CREATE TRIGGER TR_StockControl
AFTER INSERT ON order_details
FOR EACH ROW
BEGIN
UPDATE product_variants
SET stock = stock - NEW.quantity
WHERE variant_id = NEW.variant_id;
END;

-- ESTO DISPARA EL TRIGGER
INSERT INTO order_details (quantity, price, order_id, variant_id)
VALUES (2, 100, 1, 1);

-- VER RESULTADO
SELECT variant_id, stock FROM product_variants;



