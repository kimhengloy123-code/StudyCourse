-- ============================================================================
-- មេរៀនទី 11: Transactions, Row Locking & JSON ក្នុង MySQL 8 — 🔴 Advanced
-- ============================================================================
-- 1. Transaction (ACID) : ធានាថាប្រតិបត្តិការច្រើនជំហាន (ដូចជា វេរលុយ ឬ បង្កើតវិក្កយបត្រ+កាត់ស្តុក)
--    ត្រូវតែ "ជោគជ័យទាំងអស់គ្នា (COMMIT)" ឬបើដាច់ភ្លើង/Error កណ្ដាលទី ត្រូវ "ត្រឡប់ក្រោយទាំងអស់ (ROLLBACK)"!
-- 2. JSON Functions     : របៀបរក្សាទុក និង Query ទិន្នន័យទម្រង់ JSON ដោយផ្ទាល់ក្នុង MySQL 8។
-- ============================================================================

USE cambodia_shop;

-- ============================================================================
-- ផ្នែកទី 1: Transactions (START TRANSACTION, COMMIT, ROLLBACK, SAVEPOINT)
-- ============================================================================
/*
 គោលការណ៍ ACID របស់ InnoDB Engine ក្នុង MySQL:
 • A - Atomicity   : ធ្វើទាំងអស់ ឬមិនធ្វើសោះ (All or Nothing)
 • C - Consistency : ទិន្នន័យគោរពតាម Constraints ជានិច្ចមុននិងក្រោយប្រតិបត្តិការ
 • I - Isolation   : Transaction ច្រើនរត់ដំណាលគ្នាមិនរំខាន ឬធ្វើឲ្យច្រឡំទិន្នន័យគ្នា
 • D - Durability  : ពេល COMMIT រួច ទិន្នន័យមិនបាត់បង់ឡើយទោះបីរលត់ Server ភ្លាមក៏ដោយ
*/

-- ឧទាហរណ៍ទី 1: ការបញ្ជាទិញថ្មី + កាត់ស្តុកទំនិញក្នុង Transaction តែមួយ (ជាមួយ Row Locking `FOR UPDATE`)
START TRANSACTION;

-- ចាក់សោជួរទំនិញលេខ 1 បណ្ដោះអាសន្ន (`FOR UPDATE`) កុំឲ្យអ្នកទិញផ្សេងកាត់ស្តុកជាន់គ្នាក្នុងវិនាទីតែមួយ!
SELECT stock INTO @available_stock
FROM products
WHERE product_id = 1
FOR UPDATE;

-- បង្កើតវិក្កយបត្រថ្មី
INSERT INTO orders (customer_id, emp_id, order_date, status, payment_method)
VALUES (2, 5, NOW(), 'Completed', 'KHQR');

SET @new_order_id = LAST_INSERT_ID();

-- បញ្ចូលទំនិញក្នុងវិក្កយបត្រ
INSERT INTO order_items (order_id, product_id, quantity, unit_price, discount)
VALUES (@new_order_id, 1, 1, 650.00, 0.00);

-- កាត់ស្តុកទំនិញចេញ 1 គ្រឿង
UPDATE products
SET stock = stock - 1
WHERE product_id = 1;

-- នៅត្រង់នេះ៖
-- • បើគ្រប់យ៉ាងត្រឹមត្រូវ យើងសរសេរ `COMMIT;` ដើម្បីរក្សាទុកជាផ្លូវការ។
-- • ក្នុងមេរៀននេះ យើងប្រើ `ROLLBACK;` ដើម្បីបោះបង់ការសាកល្បង កុំឲ្យប៉ះពាល់ទិន្នន័យដើម!
ROLLBACK;

-- ផ្ទៀងផ្ទាត់ថាស្តុកទំនិញលេខ 1 នៅមាន 15 ដដែលក្រោយពេល ROLLBACK!
SELECT product_id, product_name, stock FROM products WHERE product_id = 1;

-- ============================================================================
-- ផ្នែកទី 2: SAVEPOINT — ត្រឡប់ក្រោយតែមួយផ្នែកនៃ Transaction
-- ============================================================================
START TRANSACTION;

UPDATE products SET stock = stock + 10 WHERE product_id = 4;
SAVEPOINT after_rice_restock;

UPDATE products SET stock = stock + 50 WHERE product_id = 5;
-- បើយើងប្ដូរចិត្តមិនចង់ថែមស្តុកទំនិញលេខ 5 ទេ តែចង់រក្សាទំនិញលេខ 4៖
ROLLBACK TO SAVEPOINT after_rice_restock;

-- បោះបង់ទាំងអស់វិញសម្រាប់មេរៀន៖
ROLLBACK;

-- ============================================================================
-- ផ្នែកទី 3: ការប្រើប្រាស់ JSON ក្នុង MySQL 8 (NoSQL + SQL រួមគ្នា!)
-- ============================================================================
-- ក្នុងតារាង `customers` មានជួរឈរ `preferences` ជាប្រភេទ `JSON`
-- ឧទាហរណ៍ទិន្នន័យ៖ {"vip": true, "lang": "km", "tags": ["electronics", "coffee"]}
-- សញ្ញាពិសេសក្នុង MySQL:
--   • `col->'$.key'`  : ទាញយកតម្លៃ JSON (នៅមានសញ្ញាធ្មេញកណ្ដុរ "km")
--   • `col->>'$.key'` : ទាញយកជាអក្សរស្អាត (គ្មានសញ្ញាធ្មេញកណ្ដុរ km) -> ប្រើញឹកញាប់បំផុត!

-- 3.1 ទាញយកតម្លៃចេញពី JSON Object និង JSON Array
SELECT
    customer_id,
    full_name,
    preferences->>'$.lang'    AS preferred_language,
    preferences->'$.vip'      AS is_vip,
    preferences->'$.tags[0]'  AS first_interest_tag
FROM customers
WHERE preferences IS NOT NULL;

-- 3.2 Filter អតិថិជនដែលមាន tag 'electronics' នៅក្នុង JSON Array (`JSON_CONTAINS`)
SELECT
    customer_id,
    full_name,
    city,
    preferences
FROM customers
WHERE JSON_CONTAINS(preferences, '"electronics"', '$.tags');

-- 3.3 កែប្រែ ឬបន្ថែម Key ក្នុង JSON ដោយមិនបាច់សរសេរជាន់លើ JSON ទាំងមូល (`JSON_SET`)
-- សាកល្បងក្នុង SELECT (មិនកែតារាងពិត):
SELECT
    full_name,
    JSON_SET(preferences, '$.theme', 'dark', '$.lang', 'km') AS updated_json
FROM customers
WHERE customer_id = 3;

-- 3.4 JSON_TABLE (MySQL 8.0+) — បំបែក JSON Array ឲ្យក្លាយជាជួរដេកតារាង SQL ធម្មតា!
SELECT
    c.customer_id,
    c.full_name,
    jt.tag_name
FROM customers c,
JSON_TABLE(
    c.preferences,
    '$.tags[*]' COLUMNS (
        tag_name VARCHAR(50) PATH '$'
    )
) AS jt;


-- ============================================================================
-- 📝 លំហាត់អនុវត្តន៍ (Exercises)
-- ============================================================================
-- លំហាត់ 1: ទាញយកអតិថិជនទាំងអស់ដែលក្នុង `preferences` មានកំណត់ `vip = true`
--          (`WHERE preferences->'$.vip' = true`)។

-- លំហាត់ 2: ប្រើ `JSON_TABLE` រួមជាមួយ `GROUP BY` ដើម្បីរាប់មើលថាតើ `tag_name` នីមួយៗ
--          (ឧ. 'electronics', 'food', 'clothing'...) មានអតិថិជនចូលចិត្តប៉ុន្មាននាក់!


-- ============================================================================
-- ✅ ចម្លើយគំរូ (Solutions)
-- ============================================================================
/*
-- ចម្លើយលំហាត់ 1:
SELECT
    customer_id,
    full_name,
    city,
    preferences->>'$.lang' AS lang
FROM customers
WHERE preferences->'$.vip' = true;

-- ចម្លើយលំហាត់ 2:
SELECT
    jt.tag_name,
    COUNT(*) AS interested_customers
FROM customers c,
JSON_TABLE(
    c.preferences,
    '$.tags[*]' COLUMNS (tag_name VARCHAR(50) PATH '$')
) AS jt
GROUP BY jt.tag_name
ORDER BY interested_customers DESC;
*/
