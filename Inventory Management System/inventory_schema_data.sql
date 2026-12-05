-- =====================================================================
-- Inventory and Stock Management System  (CSE 205 DBMS, Group 8)
-- Run top to bottom on MySQL 8.0.16 or newer:  source inventory_schema_data.sql;
-- Sections: 1 Tables | 2 Sample data | 3 Indexes | 4 Views
-- =====================================================================

DROP DATABASE IF EXISTS inventory_db;
CREATE DATABASE inventory_db;
USE inventory_db;

-- =====================================================================
-- 1. TABLE CREATION (parents first, so foreign keys have a target)
-- =====================================================================

CREATE TABLE Category (
    category_id   INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(50) NOT NULL UNIQUE
) ENGINE = InnoDB;

CREATE TABLE Supplier (
    supplier_id   INT AUTO_INCREMENT PRIMARY KEY,
    supplier_name VARCHAR(100) NOT NULL,
    phone         VARCHAR(20)  NOT NULL,
    email         VARCHAR(100) UNIQUE,
    address       VARCHAR(200)
) ENGINE = InnoDB;

CREATE TABLE Product (
    product_id     INT AUTO_INCREMENT PRIMARY KEY,
    product_name   VARCHAR(100) NOT NULL,
    category_id    INT NOT NULL,
    price          DECIMAL(10,2) NOT NULL CHECK (price > 0),
    stock_quantity INT NOT NULL DEFAULT 0 CHECK (stock_quantity >= 0),
    FOREIGN KEY (category_id) REFERENCES Category(category_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE Purchase (
    purchase_id   INT AUTO_INCREMENT PRIMARY KEY,
    supplier_id   INT NOT NULL,
    purchase_date DATE NOT NULL DEFAULT (CURRENT_DATE),
    FOREIGN KEY (supplier_id) REFERENCES Supplier(supplier_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE Sale (
    sale_id       INT AUTO_INCREMENT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    sale_date     DATE NOT NULL DEFAULT (CURRENT_DATE)
) ENGINE = InnoDB;

CREATE TABLE PurchaseDetail (
    purchase_id INT NOT NULL,
    product_id  INT NOT NULL,
    quantity    INT NOT NULL CHECK (quantity > 0),
    unit_cost   DECIMAL(10,2) NOT NULL CHECK (unit_cost > 0),
    PRIMARY KEY (purchase_id, product_id),
    FOREIGN KEY (purchase_id) REFERENCES Purchase(purchase_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES Product(product_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE SaleDetail (
    sale_id    INT NOT NULL,
    product_id INT NOT NULL,
    quantity   INT NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(10,2) NOT NULL CHECK (unit_price > 0),
    PRIMARY KEY (sale_id, product_id),
    FOREIGN KEY (sale_id) REFERENCES Sale(sale_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES Product(product_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE = InnoDB;

-- =====================================================================
-- 2. SAMPLE DATA (10 categories, 10 suppliers, 31 products,
--    10 purchases, 12 sales, plus detail rows)
-- =====================================================================

INSERT INTO Category (category_name) VALUES
('Electronics'), ('Groceries'), ('Stationery'), ('Furniture'), ('Clothing'),
('Electrical'), ('Computers'), ('Books'), ('Toys'), ('Sports Goods');

INSERT INTO Supplier (supplier_name, phone, email, address) VALUES
('TechSource Ltd',        '01711000001', 'sales@techsource.com',        'Banani, Dhaka'),
('FreshMart Foods',       '01711000002', 'info@freshmart.com',          'Agrabad, Chattogram'),
('PaperWorld',            '01711000003', 'orders@paperworld.com',       'Mirpur, Dhaka'),
('HomeComfort Co.',       '01711000004', 'contact@homecomfort.com',     'Uttara, Dhaka'),
('StyleWear BD',          '01711000005', 'hello@stylewear.com',         'Narayanganj'),
('Bright Electricals',    '01711000006', 'sales@brightelectricals.com', 'Nawabpur, Dhaka'),
('PowerHome Appliances',  '01711000007', 'info@powerhome.com',          'Gulshan, Dhaka'),
('Star Tech Distribution','01711000008', 'sales@startechdist.com',      'Elephant Road, Dhaka'),
('Compu Zone',            '01711000009', 'info@compuzone.com',          'Agargaon, Dhaka'),
('Global Traders',        '01711000010', 'info@globaltraders.com',      'Motijheel, Dhaka');

INSERT INTO Product (product_name, category_id, price, stock_quantity) VALUES
('Wireless Mouse',            1,  25.00, 0),
('USB Keyboard',              1,  45.00, 0),
('LED Monitor 22"',           1, 180.00, 0),
('Basmati Rice 5kg',          2,  12.50, 0),
('Cooking Oil 2L',            2,   9.75, 0),
('A4 Paper Ream',             3,   6.50, 0),
('Ball Pen Box',              3,   4.25, 0),
('Office Chair',              4,  95.00, 0),
('Study Table',               4, 140.00, 0),
('Cotton T-Shirt',            5,  15.00, 0),
('LED Bulb 12W',              6,   3.50, 0),
('Ceiling Fan 56"',           6,  65.00, 0),
('Extension Board 4-Socket',  6,  12.00, 0),
('Electric Kettle 1.8L',      6,  28.00, 0),
('Table Lamp',                6,  18.00, 0),
('Copper Wire 1.5mm (90m)',   6,  40.00, 0),
('Modular Switch',            6,   2.50, 0),
('Rice Cooker 1.8L',          6,  42.00, 0),
('Electric Iron',             6,  22.00, 0),
('Rechargeable AA (4-pack)',  6,   7.50, 0),
('Laptop 15.6" Core i5',      7, 650.00, 0),
('Desktop PC Core i3',        7, 420.00, 0),
('SSD 512GB',                 7,  55.00, 0),
('RAM DDR4 8GB',              7,  28.00, 0),
('Wi-Fi Router Dual Band',    7,  35.00, 0),
('HD Webcam',                 7,  30.00, 0),
('External HDD 1TB',          7,  60.00, 0),
('Laser Printer',             7, 150.00, 0),
('Laptop Bag',                7,  20.00, 0),
('HDMI Cable 1.5m',           7,   5.00, 0),
('USB Flash Drive 64GB',      7,   8.00, 0);   -- never purchased or sold (used by the LEFT JOIN demo)

INSERT INTO Purchase (supplier_id, purchase_date) VALUES
(1, '2025-01-05'),
(2, '2025-01-12'),
(3, '2025-01-20'),
(4, '2025-02-02'),
(5, '2025-02-10'),
(6, '2025-03-10'),
(7, '2025-03-15'),
(8, '2025-04-02'),
(9, '2025-04-08'),
(1, '2025-04-20');   -- supplier 10 (Global Traders) has no purchases (used by the RIGHT JOIN demo)

INSERT INTO PurchaseDetail (purchase_id, product_id, quantity, unit_cost) VALUES
(1, 1, 100,  18.00),
(1, 2,  60,  32.00),
(1, 3,  25, 140.00),
(2, 4, 200,   9.00),
(2, 5, 150,   7.50),
(3, 6, 300,   4.50),
(3, 7, 500,   2.50),
(4, 8,  40,  70.00),
(4, 9,  20, 105.00),
(5, 10, 120,  9.00),
(5, 1,  50,  19.00),
(6, 11, 500,  2.20),
(6, 12,  50, 48.00),
(6, 13, 150,  8.00),
(6, 15,  80, 12.00),
(6, 16,  60, 28.00),
(6, 17, 400,  1.50),
(7, 14,  60, 20.00),
(7, 18,  40, 31.00),
(7, 19,  70, 15.00),
(7, 20, 200,  4.80),
(7, 12,  30, 49.00),
(8, 21,  30, 520.00),
(8, 22,  25, 330.00),
(8, 23, 100,  40.00),
(8, 24, 120,  20.00),
(8, 28,  15, 115.00),
(9, 25,  60,  26.00),
(9, 26,  50,  20.00),
(9, 27,  45,  46.00),
(9, 29,  80,  12.00),
(9, 30, 200,   2.50),
(9, 23,  50,  41.00),
(10, 1,  40,  20.00),
(10, 2,  30,  34.00);

INSERT INTO Sale (customer_name, sale_date) VALUES
('Rahim Traders',       '2025-02-15'),
('Karim Store',         '2025-02-18'),
('Nusrat Jahan',        '2025-02-20'),
('Office Plus Ltd',     '2025-02-25'),
('Fashion Hub',         '2025-03-01'),
('Salma Akter',         '2025-03-05'),
('Green Electric Shop', '2025-03-20'),
('Home Needs BD',       '2025-03-22'),
('Rafiq Hardware',      '2025-03-25'),
('Digital World',       '2025-04-15'),
('Campus Computers',    '2025-04-18'),
('Tanvir Ahmed',        '2025-04-22');

INSERT INTO SaleDetail (sale_id, product_id, quantity, unit_price) VALUES
(1, 1,  30,  25.00),
(1, 2,  20,  45.00),
(1, 3,   5, 180.00),
(2, 4,  50,  12.50),
(2, 5,  40,   9.75),
(3, 6, 100,   6.50),
(3, 7, 150,   4.25),
(4, 8,  10,  95.00),
(4, 9,   5, 140.00),
(4, 6,  50,   6.50),
(5, 10, 40,  15.00),
(6, 1,  10,  25.00),
(6, 10, 15,  15.00),
(7, 11, 200,  3.50),
(7, 12,  15, 65.00),
(7, 13,  60, 12.00),
(7, 17, 150,  2.50),
(8, 14,  25, 28.00),
(8, 18,  12, 42.00),
(8, 19,  30, 22.00),
(8, 20,  80,  7.50),
(9, 16,  20, 40.00),
(9, 15,  35, 18.00),
(9, 11, 100,  3.50),
(9, 12,  10, 65.00),
(10, 21, 10, 650.00),
(10, 23, 40,  55.00),
(10, 24, 30,  28.00),
(10, 30, 60,   5.00),
(11, 22,  8, 420.00),
(11, 25, 20,  35.00),
(11, 26, 15,  30.00),
(11, 29, 25,  20.00),
(12, 27, 12,  60.00),
(12, 28,  4, 150.00),
(12, 23, 30,  55.00),
(12, 21,  5, 650.00);

-- Stock = total purchased - total sold, so the starting stock matches the data above.
UPDATE Product p
SET stock_quantity =
      COALESCE((SELECT SUM(quantity) FROM PurchaseDetail WHERE product_id = p.product_id), 0)
    - COALESCE((SELECT SUM(quantity) FROM SaleDetail     WHERE product_id = p.product_id), 0)
WHERE p.product_id > 0;

-- =====================================================================
-- 3. INDEXES (speed up searching products by name and sales by date)
-- =====================================================================

CREATE INDEX idx_product_name ON Product(product_name);
CREATE INDEX idx_sale_date    ON Sale(sale_date);

-- =====================================================================
-- 4. VIEWS
-- =====================================================================

-- View 1: product-wise inventory report with a stock status label
CREATE OR REPLACE VIEW v_stock_status AS
SELECT p.product_id, p.product_name, c.category_name, p.price, p.stock_quantity,
       CASE WHEN p.stock_quantity = 0   THEN 'OUT'
            WHEN p.stock_quantity <= 20 THEN 'LOW'
            ELSE 'OK' END AS stock_status
FROM Product p
JOIN Category c ON c.category_id = p.category_id;

-- View 2: total amount of every sale
CREATE OR REPLACE VIEW v_sales_report AS
SELECT s.sale_id, s.sale_date, s.customer_name,
       SUM(d.quantity)               AS total_items,
       SUM(d.quantity * d.unit_price) AS sale_total
FROM Sale s
JOIN SaleDetail d ON d.sale_id = s.sale_id
GROUP BY s.sale_id, s.sale_date, s.customer_name;

-- View 3: total amount of every purchase
CREATE OR REPLACE VIEW v_purchase_report AS
SELECT pu.purchase_id, pu.purchase_date, su.supplier_name,
       SUM(d.quantity)                AS total_items,
       SUM(d.quantity * d.unit_cost)  AS purchase_total
FROM Purchase pu
JOIN Supplier su       ON su.supplier_id = pu.supplier_id
JOIN PurchaseDetail d  ON d.purchase_id  = pu.purchase_id
GROUP BY pu.purchase_id, pu.purchase_date, su.supplier_name;
