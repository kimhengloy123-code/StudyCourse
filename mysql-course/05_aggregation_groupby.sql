-- ============================================================================
-- មេរៀនទី 05: ការសង្ខេបទិន្នន័យ (Aggregation, GROUP BY, HAVING) — 🟡 Intermediate
-- ============================================================================
-- សំណួរអាជីវកម្មភាគច្រើនមិនមែនសួររកជួរទិន្នន័យនីមួយៗទេ តែសួររក "សរុប" ដូចជា៖
-- "ខែនេះលក់បានប៉ុន្មានដុល្លារ?", "ផ្នែកណាចំណាយប្រាក់ខែច្រើនជាងគេ?", "ទីក្រុងណាមានអតិថិជនច្រើនជាងគេ?"
-- ============================================================================

USE cambodia_shop;

-- ============================================================================
-- ផ្នែកទី 1: Aggregate Functions សំខាន់ៗទាំង 6 ក្នុង MySQL
-- ============================================================================
-- • COUNT(*)         : រាប់ចំនួនជួរដេកសរុប (រាប់ទាំងជួរដែលមាន NULL)
-- • COUNT(column)    : រាប់តែជួរដែលជួរឈរនោះ មិនមែន NULL!
-- • COUNT(DISTINCT c): រាប់ចំនួនតម្លៃខុសៗគ្នា (មិនរាប់ស្ទួន)
-- • SUM(column)      : ផលបូកសរុប
-- • AVG(column)      : មធ្យមភាគ
-- • MIN() / MAX()    : តម្លៃតូចបំផុត / ធំបំផុត
-- • GROUP_CONCAT()   : ភ្ជាប់អក្សរពីច្រើនជួរក្នុងក្រុមតែមួយមកជាជួរតែមួយ (ពិសេសក្នុង MySQL!)

SELECT
    COUNT(*)                AS total_customers,
    COUNT(phone)            AS customers_with_phone,   -- មិនរាប់អ្នកដែល phone IS NULL ទេ!
    COUNT(DISTINCT city)    AS distinct_cities
FROM customers;

SELECT
    COUNT(*)                AS total_employees,
    SUM(salary)             AS monthly_payroll,
    ROUND(AVG(salary), 2)   AS avg_salary,
    MIN(salary)             AS min_salary,
    MAX(salary)             AS max_salary
FROM employees;

-- ============================================================================
-- ផ្នែកទី 2: GROUP BY — ការផ្ដុំទិន្នន័យជាក្រុមៗ
-- ============================================================================
-- ⚠️ ច្បាប់សំខាន់ (ONLY_FULL_GROUP_BY ក្នុង MySQL 8):
-- រាល់ជួរឈរក្នុង SELECT ដែលមិនបានដាក់ក្នុង Aggregate Function (SUM, COUNT...)
-- ត្រូវតែមានវត្តមាននៅក្នុង GROUP BY!

-- 2.1 សង្ខេបចំនួនទំនិញ តម្លៃមធ្យម និងតម្លៃស្តុកសរុប តាមប្រភេទទំនិញ (category)
SELECT
    category,
    COUNT(*)                       AS product_count,
    ROUND(AVG(unit_price), 2)      AS avg_price,
    SUM(stock)                     AS total_units_in_stock,
    SUM(unit_price * stock)        AS total_stock_value
FROM products
GROUP BY category
ORDER BY total_stock_value DESC;

-- 2.2 ប្រើ GROUP_CONCAT ដើម្បីមើលបញ្ជីឈ្មោះអតិថិជនតាមទីក្រុងនីមួយៗក្នុងជួរតែមួយ!
SELECT
    city,
    COUNT(*) AS customer_count,
    GROUP_CONCAT(full_name ORDER BY full_name SEPARATOR ', ') AS customer_names
FROM customers
GROUP BY city
ORDER BY customer_count DESC;

-- 2.3 GROUP BY តាមពេលវេលា (ឧ. ចំនួនការបញ្ជាទិញប្រចាំខែ និងតាមវិធីបង់ប្រាក់)
SELECT
    DATE_FORMAT(order_date, '%Y-%m') AS order_month,
    COUNT(*)                         AS total_orders,
    -- តិចនិក Conditional Aggregation (Pivot ទិន្នន័យដោយប្រើ SUM + CASE/IF):
    SUM(IF(status = 'Completed', 1, 0)) AS completed_orders,
    SUM(IF(status = 'Cancelled', 1, 0)) AS cancelled_orders,
    SUM(IF(status = 'Pending',   1, 0)) AS pending_orders
FROM orders
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY order_month;

-- ============================================================================
-- ផ្នែកទី 3: WHERE vs HAVING (ខុសគ្នាដូចម្ដេច?)
-- ============================================================================
-- • WHERE  : ចម្រាញ់ជួរដេក **មុនពេល** GROUP BY (មិនអាចដាក់ COUNT, SUM, AVG ក្នុង WHERE បានទេ!)
-- • HAVING : ចម្រាញ់ក្រុមទិន្នន័យ **ក្រោយពេល** GROUP BY (ប្រើជាមួយ COUNT, SUM, AVG...)

-- ឧទាហរណ៍៖ រកវិក្កយបត្រណាដែលមានតម្លៃសរុបលើសពី $200
SELECT
    order_id,
    COUNT(*)                                  AS item_types,
    SUM(quantity)                             AS total_qty,
    SUM((quantity * unit_price) - discount)   AS order_total
FROM order_items
GROUP BY order_id
HAVING order_total > 200
ORDER BY order_total DESC;

-- ============================================================================
-- ផ្នែកទី 4: WITH ROLLUP — បន្ថែមជួរ "សរុបរួម (Grand Total)" ស្វ័យប្រវត្តិ!
-- ============================================================================
SELECT
    IFNULL(category, '📌 សរុបរួមទាំងអស់ (GRAND TOTAL)') AS category_name,
    COUNT(*)                AS product_count,
    SUM(stock)              AS total_stock,
    SUM(unit_price * stock) AS stock_value
FROM products
GROUP BY category WITH ROLLUP;


-- ============================================================================
-- 📝 លំហាត់អនុវត្តន៍ (Exercises)
-- ============================================================================
-- លំហាត់ 1: រាប់ចំនួនការបញ្ជាទិញសរុបតាមវិធីបង់ប្រាក់ (`payment_method`) តែគិតចំពោះការបញ្ជាទិញ
--          ដែល `status = 'Completed'` ប៉ុណ្ណោះ រួចតម្រៀបពីច្រើនទៅតិច។

-- លំហាត់ 2: គណនាប្រាក់ខែសរុប និងប្រាក់ខែមធ្យមតាម `dept_id` ក្នុងតារាង `employees` (មិនយកអ្នកដែល `dept_id IS NULL`)
--          ហើយបង្ហាញតែផ្នែកណាដែលមានបុគ្គលិកចាប់ពី 3 នាក់ឡើងទៅ (`HAVING`)។

-- លំហាត់ 3: ក្នុងតារាង `order_items` រក `product_id` ណាដែលលក់ដាច់សរុប (`SUM(quantity)`) ចាប់ពី 5 ឯកតាឡើងទៅ។


-- ============================================================================
-- ✅ ចម្លើយគំរូ (Solutions)
-- ============================================================================
/*
-- ចម្លើយលំហាត់ 1:
SELECT
    payment_method,
    COUNT(*) AS completed_order_count
FROM orders
WHERE status = 'Completed'
GROUP BY payment_method
ORDER BY completed_order_count DESC;

-- ចម្លើយលំហាត់ 2:
SELECT
    dept_id,
    COUNT(*)              AS emp_count,
    SUM(salary)           AS total_salary,
    ROUND(AVG(salary), 2) AS avg_salary
FROM employees
WHERE dept_id IS NOT NULL
GROUP BY dept_id
HAVING COUNT(*) >= 3;

-- ចម្លើយលំហាត់ 3:
SELECT
    product_id,
    SUM(quantity)                           AS total_sold_qty,
    SUM((quantity * unit_price) - discount) AS total_revenue
FROM order_items
GROUP BY product_id
HAVING total_sold_qty >= 5
ORDER BY total_sold_qty DESC;
*/
