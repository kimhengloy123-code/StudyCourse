-- ============================================================================
-- មេរៀនទី 03: ការចម្រាញ់ និងតម្រៀបទិន្នន័យ (Filtering & Sorting) — 🟢 Beginner
-- ============================================================================
-- ក្នុងការងារជាក់ស្ដែង យើងកម្រទាញយកតារាងទាំងមូលណាស់។ យើងប្រើ WHERE, ORDER BY,
-- LIMIT និង DISTINCT ដើម្បីស្វែងរកទិន្នន័យឲ្យចំគោលដៅ។
-- ============================================================================

USE cambodia_shop;

-- ============================================================================
-- ផ្នែកទី 1: សញ្ញាប្រៀបធៀប និង AND / OR / NOT
-- ============================================================================
-- សញ្ញាប្រៀបធៀប៖ =, != (ឬ <>), >, >=, <, <=

-- 1.1 រកបុគ្គលិកដែលមានប្រាក់ខែចាប់ពី $1,000 ឡើងទៅ និងជាមនុស្សស្រី ('F')
SELECT emp_id, full_name, gender, salary
FROM employees
WHERE salary >= 1000 AND gender = 'F';

-- 1.2 ប្រយ័ត្នពេលប្រើ AND លាយជាមួយ OR -> ត្រូវប្រើវង់ក្រចក () ជានិច្ច!
-- រកទំនិញប្រភេទ 'Electronics' ឬ 'Furniture' ដែលមានតម្លៃក្រោម $300
SELECT product_name, category, unit_price
FROM products
WHERE (category = 'Electronics' OR category = 'Furniture')
  AND unit_price < 300;

-- ============================================================================
-- ផ្នែកទី 2: IN, NOT IN, និង BETWEEN
-- ============================================================================

-- 2.1 IN — ជំនួសការសរសេរ OR ច្រើនដង
SELECT customer_id, full_name, city
FROM customers
WHERE city IN ('Phnom Penh', 'Siem Reap', 'Kampot');

-- 2.2 BETWEEN ... AND ... — រាប់បញ្ចូលទាំងតម្លៃដើម និងតម្លៃចុង (>= និង <=)
SELECT emp_id, full_name, hire_date, salary
FROM employees
WHERE hire_date BETWEEN '2021-01-01' AND '2023-12-31';

-- ============================================================================
-- ផ្នែកទី 3: ការស្វែងរកអក្សរជាមួយ LIKE និង REGEXP
-- ============================================================================
-- ក្នុង LIKE:
--   • %  តំណាងឲ្យអក្សរអ្វីក៏បាន ចំនួនប៉ុន្មានតួក៏បាន (0 ឬច្រើនតួ)
--   • _  តំណាងឲ្យអក្សរ 1 តួគត់

-- 3.1 រកអតិថិជនដែលមានលេខទូរស័ព្ទក្បាល '012' ឬ '015'
SELECT full_name, phone
FROM customers
WHERE phone LIKE '012%' OR phone LIKE '015%';

-- 3.2 រកទំនិញដែលមានពាក្យ 'ខ្មែរ' នៅកន្លែងណាក៏បានក្នុងឈ្មោះ
SELECT product_id, product_name, category
FROM products
WHERE product_name LIKE '%ខ្មែរ%';

-- 3.3 REGEXP (Regular Expression) — ខ្លាំងជាង LIKE នៅពេលស្វែងរកលំនាំស្មុគស្មាញ
-- ឧទាហរណ៍៖ រកអតិថិជនដែលលេខទូរស័ព្ទចាប់ផ្ដើមដោយ 010, 012, 015, ឬ 017
SELECT full_name, phone
FROM customers
WHERE phone REGEXP '^01[0257]';

-- ============================================================================
-- ផ្នែកទី 4: ការត្រួតពិនិត្យតម្លៃទទេ (IS NULL / IS NOT NULL)
-- ============================================================================
-- ⚠️ កំហុសញឹកញាប់បំផុត៖ សរសេរ `WHERE phone = NULL` (ខុស! វានឹងមិនចេញអ្វីសោះ!)
-- ព្រោះ NULL មានន័យថា "មិនដឹងតម្លៃ" ដូច្នេះត្រូវប្រើ `IS NULL` ឬ `IS NOT NULL`។
-- (MySQL ក៏មានសញ្ញា `<=>` ហៅថា NULL-safe equal ផងដែរ ឧ. `phone <=> NULL`)

SELECT customer_id, full_name, city, phone
FROM customers
WHERE phone IS NULL;

-- រកបុគ្គលិកដែលគ្មានប្រធានគ្រប់គ្រងផ្ទាល់ (Top Manager) ឬមិនទាន់មានផ្នែក
SELECT emp_id, full_name, dept_id, manager_id
FROM employees
WHERE manager_id IS NULL OR dept_id IS NULL;

-- ============================================================================
-- ផ្នែកទី 5: DISTINCT, ORDER BY, និង LIMIT / OFFSET (Pagination)
-- ============================================================================

-- 5.1 DISTINCT — បង្ហាញតម្លៃមិនឲ្យស្ទួនគ្នា (ឧ. តើអតិថិជនយើងមកពីទីក្រុងណាខ្លះ?)
SELECT DISTINCT city
FROM customers
ORDER BY city ASC;

-- 5.2 ORDER BY — តម្រៀបទិន្នន័យ (ASC = តូចទៅធំ [Default], DESC = ធំទៅតូច)
-- តម្រៀបតាមប្រភេទទំនិញ (A->Z) រួចបើប្រភេទដូចគ្នា តម្រៀបតាមតម្លៃពីថ្លៃទៅថោក
SELECT category, product_name, unit_price
FROM products
ORDER BY category ASC, unit_price DESC;

-- 5.3 LIMIT & OFFSET — ប្រើសម្រាប់យក Top N ឬបែងចែកទំព័រ (Pagination ក្នុង Website/App)
-- ទំនិញថ្លៃបំផុតទាំង 3:
SELECT product_name, unit_price
FROM products
ORDER BY unit_price DESC
LIMIT 3;

-- ទំព័រទី 2 (ក្នុង 1 ទំព័របង្ហាញ 3 ទំនិញ -> រំលង 3 ជួរដំបូង យក 3 ជួរបន្ទាប់):
SELECT product_name, unit_price
FROM products
ORDER BY unit_price DESC
LIMIT 3 OFFSET 3;


-- ============================================================================
-- 📝 លំហាត់អនុវត្តន៍ (Exercises)
-- ============================================================================
-- លំហាត់ 1: រកបញ្ជីការបញ្ជាទិញ (orders) ដែលបង់ប្រាក់តាម 'KHQR' ឬ 'ABA Pay'
--          ហើយមានស្ថានភាព (status) ជា 'Completed' ដោយតម្រៀបតាមថ្ងៃបញ្ជាទិញថ្មីបំផុតមុន។

-- លំហាត់ 2: រកបុគ្គលិកដែលមានប្រាក់ខែចន្លោះពី $600 ដល់ $1,200 ហើយចូលធ្វើការក្រោយថ្ងៃ '2021-01-01'។

-- លំហាត់ 3: រកទំនិញទាំង 3 ដែលមានតម្លៃលក់ (unit_price) ថោកបំផុត ប៉ុន្តែនៅមានស្តុក (stock > 0)។


-- ============================================================================
-- ✅ ចម្លើយគំរូ (Solutions)
-- ============================================================================
/*
-- ចម្លើយលំហាត់ 1:
SELECT order_id, customer_id, order_date, status, payment_method
FROM orders
WHERE payment_method IN ('KHQR', 'ABA Pay')
  AND status = 'Completed'
ORDER BY order_date DESC;

-- ចម្លើយលំហាត់ 2:
SELECT emp_id, full_name, hire_date, salary
FROM employees
WHERE salary BETWEEN 600 AND 1200
  AND hire_date > '2021-01-01';

-- ចម្លើយលំហាត់ 3:
SELECT product_id, product_name, unit_price, stock
FROM products
WHERE stock > 0
ORDER BY unit_price ASC
LIMIT 3;
*/
