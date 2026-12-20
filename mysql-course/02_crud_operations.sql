-- ============================================================================
-- មេរៀនទី 02: ការបញ្ចូល អាន កែប្រែ និងលុបទិន្នន័យ (CRUD Operations) — 🟢 Beginner
-- ============================================================================
-- CRUD មកពីពាក្យ៖
--   • C = Create (INSERT) : បញ្ចូលទិន្នន័យថ្មី
--   • R = Read   (SELECT) : ទាញយកទិន្នន័យមកមើល
--   • U = Update (UPDATE) : កែប្រែទិន្នន័យដែលមានស្រាប់
--   • D = Delete (DELETE) : លុបទិន្នន័យ
-- ============================================================================

USE cambodia_shop;

-- ============================================================================
-- ផ្នែកទី 1: SELECT មូលដ្ឋាន (Read)
-- ============================================================================

-- 1.1 ទាញយកគ្រប់ជួរឈរទាំងអស់ (*)
SELECT * FROM departments;

-- 1.2 ទាញយកតែជួរឈរដែលត្រូវការ និងដាក់ឈ្មោះហៅក្រៅ (Alias ដោយប្រើ AS)
SELECT
    product_id   AS id,
    product_name AS ឈ្មោះទំនិញ,
    category     AS ប្រភេទ,
    unit_price   AS តម្លៃលក់,
    unit_price - cost_price AS ប្រាក់ចំណេញក្នុងមួយឯកតា
FROM products;

-- ============================================================================
-- ផ្នែកទី 2: INSERT — ការបញ្ចូលទិន្នន័យថ្មី (Create)
-- ============================================================================
-- ដើម្បីកុំឲ្យប៉ះពាល់តារាងដើម យើងបង្កើតតារាងសាកល្បងតូចមួយសិន៖
DROP TABLE IF EXISTS demo_products;
CREATE TABLE demo_products (
    sku        VARCHAR(20) PRIMARY KEY,
    name       VARCHAR(100) NOT NULL,
    price      DECIMAL(10,2) NOT NULL,
    stock      INT NOT NULL DEFAULT 0
);

-- 2.1 បញ្ចូលម្ដង 1 ជួរ
INSERT INTO demo_products (sku, name, price, stock)
VALUES ('KH-001', 'កាហ្វេមណ្ឌលគិរី 250g', 6.50, 30);

-- 2.2 បញ្ចូលម្ដងច្រើនជួរ (លឿនជាងការសរសេរ INSERT ដាច់ៗពីគ្នាច្រើនដង!)
INSERT INTO demo_products (sku, name, price, stock) VALUES
('KH-002', 'តែបៃតងគិរីរម្យ',      4.00, 50),
('KH-003', 'ទឹកឃ្មុំព្រៃធម្មជាតិ', 15.00, 20),
('KH-004', 'គ្រាប់ស្វាយចន្ទីលីង',   9.50, 45);

-- 2.3 មុខងារពិសេសរបស់ MySQL 8+: ON DUPLICATE KEY UPDATE (Upsert!)
-- បើ SKU 'KH-001' មិនទាន់មាន -> វាបញ្ចូលថ្មី (INSERT)
-- បើ SKU 'KH-001' មានរួចហើយ  -> វាបូកស្តុកបន្ថែម និងកែតម្លៃថ្មី (UPDATE) ដោយមិន Error!
INSERT INTO demo_products (sku, name, price, stock)
VALUES ('KH-001', 'កាហ្វេមណ្ឌលគិរី 250g', 7.00, 15) AS new_row
ON DUPLICATE KEY UPDATE
    price = new_row.price,
    stock = demo_products.stock + new_row.stock;

SELECT * FROM demo_products;

-- ============================================================================
-- ផ្នែកទី 3: UPDATE — ការកែប្រែទិន្នន័យ
-- ============================================================================
-- ⚠️ ច្បាប់មាស៖ មុនសរសេរ UPDATE ត្រូវប្រាកដថាមាន WHERE ជានិច្ច!
-- បើភ្លេច WHERE ទិន្នន័យគ្រប់ជួរទាំងអស់ក្នុងតារាងនឹងត្រូវកែទាំងអស់!

-- ឧទាហរណ៍៖ បញ្ចុះតម្លៃ 10% សម្រាប់ទំនិញដែលមានស្តុកលើសពី 40
UPDATE demo_products
SET price = ROUND(price * 0.90, 2)
WHERE stock > 40;

SELECT * FROM demo_products;

-- 💡 គន្លឹះសុវត្ថិភាពក្នុង MySQL CLI:
-- បើអ្នកបើក `SET sql_safe_updates = 1;` នោះ MySQL នឹងទប់ស្កាត់មិនឲ្យរត់ UPDATE ឬ DELETE
-- ណាដែលគ្មាន WHERE លើ Key column ឡើយ!

-- ============================================================================
-- ផ្នែកទី 4: DELETE — ការលុបទិន្នន័យ
-- ============================================================================
-- ⚠️ ដូច UPDATE ដែរ៖ ត្រូវដាក់ WHERE ជានិច្ច (ឬសាក SELECT * FROM ... WHERE ... មើលសិនមុនលុប!)

DELETE FROM demo_products
WHERE sku = 'KH-002';

SELECT * FROM demo_products;

-- សម្អាតតារាងសាកល្បងចេញវិញ
DROP TABLE IF EXISTS demo_products;


-- ============================================================================
-- 📝 លំហាត់អនុវត្តន៍ (Exercises)
-- ============================================================================
-- លំហាត់ 1: ទាញយក `full_name`, `city`, និង `phone` ពីតារាង `customers` ទាំងអស់។

-- លំហាត់ 2: ទាញយក `product_name`, `unit_price`, `stock` និងគណនាជួរឈរថ្មីមួយឈ្មោះ
--          `inventory_value` (តម្លៃស្តុកសរុប = unit_price * stock) ពីតារាង `products`។

-- លំហាត់ 3: បញ្ចូលអតិថិជនថ្មីម្នាក់ចូលតារាង `customers` (full_name='Sokha Chan', gender='F',
--          city='Kampong Cham', phone='011999888', email='sokha.chan@example.com')
--          បន្ទាប់មកកែ `city` របស់គាត់ទៅជា 'Phnom Penh' រួចចុងក្រោយលុបគាត់ចេញវិញតាម `email`។


-- ============================================================================
-- ✅ ចម្លើយគំរូ (Solutions)
-- ============================================================================
/*
-- ចម្លើយលំហាត់ 1:
SELECT full_name, city, phone FROM customers;

-- ចម្លើយលំហាត់ 2:
SELECT
    product_name,
    unit_price,
    stock,
    unit_price * stock AS inventory_value
FROM products;

-- ចម្លើយលំហាត់ 3:
INSERT INTO customers (full_name, gender, city, phone, email)
VALUES ('Sokha Chan', 'F', 'Kampong Cham', '011999888', 'sokha.chan@example.com');

UPDATE customers
SET city = 'Phnom Penh'
WHERE email = 'sokha.chan@example.com';

DELETE FROM customers
WHERE email = 'sokha.chan@example.com';
*/
