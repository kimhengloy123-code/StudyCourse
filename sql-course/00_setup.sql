-- =====================================================================
-- 00_setup.sql — បង្កើត Database គំរូ "ហាងកម្ពុជា" (Cambodia Shop)
-- រត់ម្តងមុនចាប់ផ្តើមរៀន:
--     cd sql-course
--     sqlite3 shop.db < 00_setup.sql
-- បើចង់ចាប់ផ្តើមឡើងវិញ (reset) គ្រាន់តែរត់ឯកសារនេះម្តងទៀត។
-- =====================================================================

PRAGMA foreign_keys = ON;

DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS employees;
DROP TABLE IF EXISTS departments;

-- ---------- 1) ផ្នែក (departments) ----------
CREATE TABLE departments (
    dept_id   INTEGER PRIMARY KEY,
    dept_name TEXT NOT NULL UNIQUE
);

INSERT INTO departments (dept_id, dept_name) VALUES
(1, 'Management'),
(2, 'Sales'),
(3, 'IT'),
(4, 'Warehouse'),
(5, 'Marketing');   -- ផ្នែកនេះមិនទាន់មានបុគ្គលិក (សម្រាប់រៀន LEFT JOIN)

-- ---------- 2) បុគ្គលិក (employees) ----------
CREATE TABLE employees (
    emp_id     INTEGER PRIMARY KEY,
    full_name  TEXT    NOT NULL,
    gender     TEXT    CHECK (gender IN ('M', 'F')),
    dept_id    INTEGER REFERENCES departments(dept_id),
    manager_id INTEGER REFERENCES employees(emp_id),  -- ប្រធានផ្ទាល់ (self reference)
    hire_date  TEXT    NOT NULL,                       -- ទម្រង់ 'YYYY-MM-DD'
    salary     REAL    NOT NULL CHECK (salary > 0)
);

INSERT INTO employees VALUES
(1,  'Sok Dara',       'M', 1, NULL, '2019-01-15', 2500),
(2,  'Chan Sreymom',   'F', 2, 1,    '2019-06-01', 1500),
(3,  'Kim Heng',       'M', 3, 1,    '2020-03-10', 1800),
(4,  'Lim Sophea',     'F', 4, 1,    '2020-08-20', 1200),
(5,  'Vann Rithy',     'M', 2, 2,    '2021-02-14', 800),
(6,  'Heng Sokha',     'F', 2, 2,    '2021-07-01', 850),
(7,  'Meas Pisey',     'F', 3, 3,    '2022-01-05', 1100),
(8,  'Ouk Vibol',      'M', 3, 3,    '2022-09-12', 950),
(9,  'Pich Channary',  'F', 4, 4,    '2023-03-01', 600),
(10, 'Ros Visal',      'M', 4, 4,    '2023-11-20', 550),
(11, 'Seng Bopha',     'F', 2, 2,    '2024-04-01', 700),
(12, 'Touch Sambath',  'M', NULL, NULL, '2024-10-01', 500); -- មិនទាន់មានផ្នែក

-- ---------- 3) អតិថិជន (customers) ----------
CREATE TABLE customers (
    customer_id INTEGER PRIMARY KEY,
    name        TEXT NOT NULL,
    gender      TEXT,
    city        TEXT,
    phone       TEXT,
    joined_date TEXT
);

INSERT INTO customers VALUES
(1,  'Dara Chea',     'M', 'Phnom Penh',     '012345678', '2024-01-10'),
(2,  'Sophal Keo',    'M', 'Siem Reap',      '015222333', '2024-02-05'),
(3,  'Malis Nhem',    'F', 'Battambang',     '017888999', '2024-02-20'),
(4,  'Bora Sim',      'M', 'Phnom Penh',     NULL,        '2024-03-15'),
(5,  'Sreyneang Ly',  'F', 'Kampot',         '096111222', '2024-04-01'),
(6,  'Vuthy Prak',    'M', 'Phnom Penh',     '088777666', '2024-05-12'),
(7,  'Kanha Mao',     'F', 'Siem Reap',      '010555444', '2024-06-30'),
(8,  'Rotha Yim',     'M', 'Sihanoukville',  '099123123', '2024-08-08'),
(9,  'Leakena Tep',   'F', 'Phnom Penh',     '070456456', '2024-09-19'),
(10, 'Piseth Hun',    'M', 'Battambang',     NULL,        '2024-12-01'); -- មិនទាន់ទិញអ្វីសោះ

-- ---------- 4) ផលិតផល (products) ----------
CREATE TABLE products (
    product_id   INTEGER PRIMARY KEY,
    product_name TEXT NOT NULL,
    category     TEXT NOT NULL,
    price        REAL NOT NULL CHECK (price >= 0),
    stock        INTEGER DEFAULT 0
);

INSERT INTO products VALUES
(1,  'Laptop Asus',        'Electronics', 650.00, 15),
(2,  'iPhone 15',          'Electronics', 999.00, 8),
(3,  'Headphones',         'Electronics', 45.50,  40),
(4,  'Rice 25kg',          'Food',        22.00,  100),
(5,  'Kampot Pepper 500g', 'Food',        12.50,  60),
(6,  'Palm Sugar 1kg',     'Food',        3.75,   80),
(7,  'Krama Scarf',        'Clothing',    8.00,   120),
(8,  'Silk Shirt',         'Clothing',    35.00,  30),
(9,  'Office Chair',       'Furniture',   120.00, 10),
(10, 'Wooden Table',       'Furniture',   250.00, 5),
(11, 'Smart Watch',        'Electronics', 199.00, 0);  -- អស់ស្តុក និងមិនដែលលក់

-- ---------- 5) ការបញ្ជាទិញ (orders) ----------
CREATE TABLE orders (
    order_id       INTEGER PRIMARY KEY,
    customer_id    INTEGER NOT NULL REFERENCES customers(customer_id),
    emp_id         INTEGER REFERENCES employees(emp_id),   -- បុគ្គលិកលក់
    order_date     TEXT NOT NULL,
    status         TEXT NOT NULL CHECK (status IN ('Completed','Pending','Cancelled')),
    payment_method TEXT
);

INSERT INTO orders VALUES
(1,  1, 5,  '2025-01-05', 'Completed', 'ABA Pay'),
(2,  2, 6,  '2025-01-12', 'Completed', 'Cash'),
(3,  1, 5,  '2025-01-20', 'Completed', 'ABA Pay'),
(4,  3, 11, '2025-02-02', 'Cancelled', 'Wing'),
(5,  4, 6,  '2025-02-14', 'Completed', 'Cash'),
(6,  5, 5,  '2025-02-28', 'Pending',   'ACLEDA'),
(7,  6, 11, '2025-03-03', 'Completed', 'ABA Pay'),
(8,  7, 6,  '2025-03-15', 'Completed', 'Wing'),
(9,  1, 2,  '2025-03-22', 'Completed', 'ABA Pay'),
(10, 8, 5,  '2025-04-01', 'Completed', 'Cash'),
(11, 9, 11, '2025-04-10', 'Completed', 'ABA Pay'),
(12, 2, 6,  '2025-04-18', 'Pending',   'Cash'),
(13, 3, 5,  '2025-05-05', 'Completed', 'Wing'),
(14, 6, 2,  '2025-05-20', 'Completed', 'ACLEDA'),
(15, 9, 11, '2025-06-01', 'Completed', 'ABA Pay');

-- ---------- 6) មុខទំនិញក្នុងការបញ្ជាទិញ (order_items) ----------
CREATE TABLE order_items (
    item_id    INTEGER PRIMARY KEY,
    order_id   INTEGER NOT NULL REFERENCES orders(order_id),
    product_id INTEGER NOT NULL REFERENCES products(product_id),
    quantity   INTEGER NOT NULL CHECK (quantity > 0),
    unit_price REAL    NOT NULL       -- តម្លៃនៅពេលលក់
);

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
(1, 1, 1, 650.00), (1, 3, 2, 45.50),
(2, 4, 3, 22.00),  (2, 6, 5, 3.75),
(3, 7, 4, 8.00),
(4, 2, 1, 999.00),
(5, 9, 2, 120.00), (5, 10, 1, 250.00),
(6, 5, 6, 12.50),
(7, 2, 1, 999.00), (7, 3, 1, 45.50),
(8, 8, 2, 35.00),  (8, 7, 3, 8.00),
(9, 4, 2, 22.00),  (9, 5, 2, 12.50),
(10, 1, 1, 620.00),
(11, 8, 3, 35.00), (11, 6, 10, 3.75),
(12, 3, 1, 45.50),
(13, 9, 1, 120.00),
(14, 1, 2, 650.00),
(15, 5, 4, 12.50), (15, 7, 2, 8.00);

SELECT '✅ Database shop.db ត្រូវបានបង្កើតរួចរាល់!' AS message;
