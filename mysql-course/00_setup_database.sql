-- ============================================================================
-- 00_setup_database.sql
-- បង្កើត Database គំរូ "cambodia_shop" សម្រាប់រៀន MySQL ពី Beginner ដល់ Advanced
-- ============================================================================
-- របៀបរត់ (Run) ក្នុង Terminal:
--   sudo mysql < 00_setup_database.sql
-- ឬបើមាន user/password:
--   mysql -u root -p < 00_setup_database.sql
--
-- បើចង់ Reset ទិន្នន័យដើមឡើងវិញ គ្រាន់តែរត់ឯកសារនេះម្ដងទៀត!
-- ============================================================================

DROP DATABASE IF EXISTS cambodia_shop;

-- ប្រើ utf8mb4 ដើម្បីអាចរក្សាទុកអក្សរខ្មែរ និង Emoji បានត្រឹមត្រូវ 100%
CREATE DATABASE cambodia_shop
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE cambodia_shop;

-- ============================================================================
-- 1. តារាងផ្នែកការងារ (departments)
-- ============================================================================
CREATE TABLE departments (
    dept_id   INT AUTO_INCREMENT PRIMARY KEY,
    dept_name VARCHAR(100) NOT NULL UNIQUE,
    location  VARCHAR(100) DEFAULT 'Phnom Penh'
) ENGINE=InnoDB;

INSERT INTO departments (dept_id, dept_name, location) VALUES
(1, 'Management', 'Phnom Penh'),
(2, 'Sales',      'Phnom Penh'),
(3, 'IT',         'Phnom Penh'),
(4, 'Warehouse',  'Kandal'),
(5, 'Marketing',  'Siem Reap'); -- ផ្នែកនេះមិនទាន់មានបុគ្គលិកទេ (ទុករៀន LEFT JOIN)

-- ============================================================================
-- 2. តារាងបុគ្គលិក (employees)
-- ============================================================================
CREATE TABLE employees (
    emp_id     INT AUTO_INCREMENT PRIMARY KEY,
    full_name  VARCHAR(120) NOT NULL,
    gender     ENUM('M', 'F') NOT NULL,
    dept_id    INT NULL,
    manager_id INT NULL,
    hire_date  DATE NOT NULL,
    salary     DECIMAL(10, 2) NOT NULL CHECK (salary > 0),
    is_active  BOOLEAN DEFAULT TRUE,
    CONSTRAINT fk_emp_dept    FOREIGN KEY (dept_id)    REFERENCES departments(dept_id) ON DELETE SET NULL,
    CONSTRAINT fk_emp_manager FOREIGN KEY (manager_id) REFERENCES employees(emp_id)    ON DELETE SET NULL
) ENGINE=InnoDB;

INSERT INTO employees (emp_id, full_name, gender, dept_id, manager_id, hire_date, salary, is_active) VALUES
(1,  'សុខ តារា (Sok Dara)',          'M', 1, NULL, '2019-01-15', 2500.00, TRUE),
(2,  'ចាន់ ស្រីមុំ (Chan Sreymom)',   'F', 2, 1,    '2019-06-01', 1500.00, TRUE),
(3,  'គឹម ហេង (Kim Heng)',            'M', 3, 1,    '2020-03-10', 1800.00, TRUE),
(4,  'លឹម សុភា (Lim Sophea)',         'F', 4, 1,    '2020-08-20', 1200.00, TRUE),
(5,  'វ៉ាន់ រិទ្ធី (Vann Rithy)',     'M', 2, 2,    '2021-02-14',  800.00, TRUE),
(6,  'ហេង សុខា (Heng Sokha)',         'F', 2, 2,    '2021-07-01',  850.00, TRUE),
(7,  'មាស ពិសី (Meas Pisey)',         'F', 3, 3,    '2022-01-05', 1100.00, TRUE),
(8,  'អ៊ុក វិបុល (Ouk Vibol)',        'M', 3, 3,    '2022-09-12',  950.00, TRUE),
(9,  'ពេជ្រ ចាន់ណារី (Pich Channary)','F', 4, 4,    '2023-03-01',  600.00, TRUE),
(10, 'រស់ វិសាល (Ros Visal)',         'M', 4, 4,    '2023-11-20',  550.00, TRUE),
(11, 'សេង បុប្ផា (Seng Bopha)',       'F', 2, 2,    '2024-04-01',  700.00, TRUE),
(12, 'ទូច សម្បត្តិ (Touch Sambath)',  'M', NULL, 1, '2024-10-01',  500.00, TRUE); -- មិនទាន់ចាត់ចូលផ្នែក

-- ============================================================================
-- 3. តារាងអតិថិជន (customers)
-- ============================================================================
CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name   VARCHAR(120) NOT NULL,
    gender      ENUM('M', 'F') NULL,
    city        VARCHAR(80) NOT NULL,
    phone       VARCHAR(20) UNIQUE NULL,
    email       VARCHAR(120) UNIQUE NULL,
    preferences JSON NULL,                  -- សម្រាប់រៀន JSON ក្នុង MySQL 8
    joined_at   DATETIME DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

INSERT INTO customers (customer_id, full_name, gender, city, phone, email, preferences, joined_at) VALUES
(1,  'Dara Chea',    'M', 'Phnom Penh',    '012345678', 'dara@example.com',    JSON_OBJECT('lang', 'km', 'vip', true,  'tags', JSON_ARRAY('electronics', 'coffee')), '2024-01-10 09:15:00'),
(2,  'Sophal Keo',   'M', 'Siem Reap',     '015222333', 'sophal@example.com',  JSON_OBJECT('lang', 'km', 'vip', false, 'tags', JSON_ARRAY('food')),                  '2024-02-05 14:20:00'),
(3,  'Malis Nhem',   'F', 'Battambang',    '017888999', 'malis@example.com',   JSON_OBJECT('lang', 'en', 'vip', false, 'tags', JSON_ARRAY('clothing')),              '2024-02-20 11:00:00'),
(4,  'Bora Sim',     'M', 'Phnom Penh',    NULL,        'bora@example.com',    NULL,                                                                                 '2024-03-15 16:45:00'),
(5,  'Sreyneang Ly', 'F', 'Kampot',        '096111222', 'neang@example.com',   JSON_OBJECT('lang', 'km', 'vip', true,  'tags', JSON_ARRAY('food', 'clothing')),      '2024-04-01 08:30:00'),
(6,  'Vuthy Prak',   'M', 'Phnom Penh',    '088777666', 'vuthy@example.com',   JSON_OBJECT('lang', 'km', 'vip', false, 'tags', JSON_ARRAY('electronics')),           '2024-05-12 19:10:00'),
(7,  'Kanha Mao',    'F', 'Siem Reap',     '010555444', 'kanha@example.com',   JSON_OBJECT('lang', 'en', 'vip', true,  'tags', JSON_ARRAY('furniture', 'clothing')), '2024-06-30 10:05:00'),
(8,  'Rotha Yim',    'M', 'Sihanoukville', '099123123', 'rotha@example.com',   NULL,                                                                                 '2024-08-08 13:50:00'),
(9,  'Leakena Tep',  'F', 'Phnom Penh',    '070456456', 'leakena@example.com', JSON_OBJECT('lang', 'km', 'vip', false, 'tags', JSON_ARRAY('electronics')),           '2024-09-19 17:25:00'),
(10, 'Piseth Hun',   'M', 'Battambang',    NULL,        NULL,                  NULL,                                                                                 '2024-12-01 12:00:00'); -- មិនទាន់ទិញអ្វីសោះ

-- ============================================================================
-- 4. តារាងផលិតផល (products)
-- ============================================================================
CREATE TABLE products (
    product_id   INT AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(150) NOT NULL,
    category     VARCHAR(60)  NOT NULL,
    cost_price   DECIMAL(10, 2) NOT NULL CHECK (cost_price >= 0),
    unit_price   DECIMAL(10, 2) NOT NULL CHECK (unit_price >= 0),
    stock        INT NOT NULL DEFAULT 0 CHECK (stock >= 0),
    created_at   DATETIME DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

INSERT INTO products (product_id, product_name, category, cost_price, unit_price, stock) VALUES
(1,  'Laptop ASUS VivoBook',   'Electronics', 520.00, 650.00,  15),
(2,  'iPhone 15 128GB',        'Electronics', 830.00, 999.00,   8),
(3,  'Wireless Headphones',    'Electronics',  25.00,  45.50,  40),
(4,  'អង្ករផ្កាម្លិះ 25kg',    'Food',         16.50,  22.00, 100),
(5,  'ម្រេចកំពត 500g',         'Food',          8.00,  12.50,  60),
(6,  'ស្ករត្នោតកំពង់ស្ពឺ 1kg', 'Food',          2.20,   3.75,  80),
(7,  'ក្រមាខ្មែរ (Krama)',     'Clothing',      4.50,   8.00, 120),
(8,  'អាវសូត្រខ្មែរ',          'Clothing',     20.00,  35.00,  30),
(9,  'Ergonomic Office Chair', 'Furniture',    75.00, 120.00,  10),
(10, 'តុឈើធ្វើការ (Desk)',     'Furniture',   160.00, 250.00,   5),
(11, 'Smart Watch Pro',        'Electronics', 130.00, 199.00,   0); -- អស់ស្តុក & មិនដែលលក់

-- ============================================================================
-- 5. តារាងការបញ្ជាទិញ (orders)
-- ============================================================================
CREATE TABLE orders (
    order_id       INT AUTO_INCREMENT PRIMARY KEY,
    customer_id    INT NOT NULL,
    emp_id         INT NULL,
    order_date     DATETIME NOT NULL,
    status         ENUM('Pending', 'Completed', 'Cancelled') NOT NULL DEFAULT 'Pending',
    payment_method ENUM('KHQR', 'ABA Pay', 'ACLEDA', 'Wing', 'Cash') NOT NULL,
    CONSTRAINT fk_order_customer FOREIGN KEY (customer_id) REFERENCES customers(customer_id) ON DELETE RESTRICT,
    CONSTRAINT fk_order_emp      FOREIGN KEY (emp_id)      REFERENCES employees(emp_id)      ON DELETE SET NULL
) ENGINE=InnoDB;

INSERT INTO orders (order_id, customer_id, emp_id, order_date, status, payment_method) VALUES
(1,  1, 5,  '2025-01-05 10:15:00', 'Completed', 'ABA Pay'),
(2,  2, 6,  '2025-01-12 14:30:00', 'Completed', 'Cash'),
(3,  1, 5,  '2025-01-20 09:45:00', 'Completed', 'KHQR'),
(4,  3, 11, '2025-02-02 16:00:00', 'Cancelled', 'Wing'),
(5,  4, 6,  '2025-02-14 11:20:00', 'Completed', 'Cash'),
(6,  5, 5,  '2025-02-28 15:10:00', 'Pending',   'ACLEDA'),
(7,  6, 11, '2025-03-03 13:05:00', 'Completed', 'ABA Pay'),
(8,  7, 6,  '2025-03-15 17:40:00', 'Completed', 'Wing'),
(9,  1, 2,  '2025-03-22 10:00:00', 'Completed', 'KHQR'),
(10, 8, 5,  '2025-04-01 12:30:00', 'Completed', 'Cash'),
(11, 9, 11, '2025-04-10 18:15:00', 'Completed', 'ABA Pay'),
(12, 5, 6,  '2025-04-18 09:20:00', 'Completed', 'KHQR');

-- ============================================================================
-- 6. តារាងលម្អិតទំនិញក្នុងវិក្កយបត្រ (order_items)
-- ============================================================================
CREATE TABLE order_items (
    order_item_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id      INT NOT NULL,
    product_id    INT NOT NULL,
    quantity      INT NOT NULL CHECK (quantity > 0),
    unit_price    DECIMAL(10, 2) NOT NULL CHECK (unit_price >= 0),
    discount      DECIMAL(10, 2) NOT NULL DEFAULT 0.00 CHECK (discount >= 0),
    CONSTRAINT fk_item_order   FOREIGN KEY (order_id)   REFERENCES orders(order_id)     ON DELETE CASCADE,
    CONSTRAINT fk_item_product FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE RESTRICT
) ENGINE=InnoDB;

INSERT INTO order_items (order_id, product_id, quantity, unit_price, discount) VALUES
(1,  1,  1, 650.00, 20.00),
(1,  3,  2,  45.50,  0.00),
(2,  4,  3,  22.00,  0.00),
(2,  5,  2,  12.50,  0.00),
(3,  2,  1, 999.00, 50.00),
(4,  8,  2,  35.00,  0.00), -- Order 4 Cancelled
(5,  7,  5,   8.00,  2.00),
(5,  6,  4,   3.75,  0.00),
(6,  9,  2, 120.00,  0.00), -- Order 6 Pending
(7,  1,  1, 650.00,  0.00),
(7,  9,  1, 120.00, 10.00),
(8, 10,  1, 250.00,  0.00),
(8,  8,  3,  35.00,  5.00),
(9,  5,  4,  12.50,  0.00),
(9,  6, 10,   3.75,  2.50),
(10, 3,  1,  45.50,  0.00),
(10, 4,  2,  22.00,  0.00),
(11, 2,  1, 999.00,  0.00),
(12, 7, 10,   8.00,  5.00),
(12, 5,  3,  12.50,  0.00);

-- ============================================================================
-- 7. តារាងកំណត់ហេតុ (audit_logs) សម្រាប់រៀន Triggers នៅកម្រិត Advanced
-- ============================================================================
CREATE TABLE audit_logs (
    log_id     INT AUTO_INCREMENT PRIMARY KEY,
    table_name VARCHAR(64)  NOT NULL,
    action     VARCHAR(32)  NOT NULL,
    record_id  INT          NOT NULL,
    details    TEXT         NULL,
    created_at DATETIME     DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

SELECT '✅ Database cambodia_shop ត្រូវបានបង្កើតដោយជោគជ័យ!' AS status_message;
