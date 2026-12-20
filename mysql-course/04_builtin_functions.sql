-- ============================================================================
-- មេរៀនទី 04: អនុគមន៍មានស្រាប់ក្នុង MySQL (Built-in Functions) — 🟢 Beginner
-- ============================================================================
-- MySQL មាន Functions ស្រាប់ៗជាច្រើនសម្រាប់កែច្នៃអក្សរ លេខ កាលបរិច្ឆេទ និងលក្ខខណ្ឌ
-- ដោយមិនចាំបាច់ទាញទិន្នន័យយកទៅកែក្នុង Python/JavaScript ទាំងអស់នោះទេ។
-- ============================================================================

USE cambodia_shop;

-- ============================================================================
-- ផ្នែកទី 1: String Functions (អនុគមន៍សម្រាប់អក្សរ)
-- ============================================================================
-- ⚠️ ចំណាំពិសេសសម្រាប់អក្សរខ្មែរ៖
--   • LENGTH(str)      : រាប់ចំនួន Bytes (អក្សរខ្មែរ 1 តួ = 3 bytes ក្នុង UTF-8!)
--   • CHAR_LENGTH(str) : រាប់ចំនួនតួអក្សរពិតប្រាកដ -> ប្រើ CHAR_LENGTH សម្រាប់អក្សរខ្មែរ!

SELECT
    product_name,
    CHAR_LENGTH(product_name)               AS char_count,
    LENGTH(product_name)                    AS byte_count,
    UPPER(category)                         AS category_upper,
    CONCAT(product_name, ' [$', unit_price, ']') AS display_label
FROM products
LIMIT 6;

-- CONCAT_WS (Concatenate With Separator) — ភ្ជាប់អក្សរដោយមានសញ្ញាខណ្ឌ និងរំលង NULL ស្វ័យប្រវត្តិ!
SELECT
    full_name,
    CONCAT_WS(' | ', full_name, city, phone) AS customer_card,
    SUBSTRING_INDEX(email, '@', -1)          AS email_domain
FROM customers;

-- TRIM, REPLACE, LEFT, RIGHT
SELECT
    TRIM('   Phnom Penh   ')                  AS cleaned_city,
    REPLACE('012-345-678', '-', '')           AS clean_phone,
    LEFT('2025-04-18', 4)                     AS year_str;

-- ============================================================================
-- ផ្នែកទី 2: Numeric / Math Functions (អនុគមន៍គណិតវិទ្យា)
-- ============================================================================
SELECT
    product_name,
    cost_price,
    unit_price,
    ROUND(((unit_price - cost_price) / cost_price) * 100, 1) AS markup_pct,
    CEIL(unit_price)                                         AS rounded_up,
    FLOOR(unit_price)                                        AS rounded_down
FROM products;

-- ============================================================================
-- ផ្នែកទី 3: Date & Time Functions (អនុគមន៍កាលបរិច្ឆេទ និងម៉ោង)
-- ============================================================================
-- មើលថ្ងៃខែម៉ោងបច្ចុប្បន្នរបស់ Server:
SELECT NOW() AS current_datetime, CURDATE() AS today_date, CURTIME() AS time_now;

-- គណនារយៈពេលធ្វើការរបស់បុគ្គលិក (គិតជាឆ្នាំ និងថ្ងៃ) និងទម្រង់កាលបរិច្ឆេទស្អាតៗ
SELECT
    full_name,
    hire_date,
    DATE_FORMAT(hire_date, '%d/%m/%Y')                  AS kh_date_format,
    YEAR(hire_date)                                     AS hire_year,
    MONTHNAME(hire_date)                                AS hire_month,
    DATEDIFF(CURDATE(), hire_date)                      AS days_worked,
    TIMESTAMPDIFF(YEAR, hire_date, CURDATE())           AS years_worked,
    DATE_ADD(hire_date, INTERVAL 3 MONTH)               AS probation_end_date
FROM employees;

-- ============================================================================
-- ផ្នែកទី 4: Conditional & NULL Functions (IF, IFNULL, COALESCE, CASE WHEN)
-- ============================================================================

-- 4.1 IFNULL និង COALESCE (ជំនួសតម្លៃ NULL ដោយតម្លៃផ្សេង)
-- COALESCE ទទួលយកតម្លៃមិនមែន NULL ទីមួយពីឆ្វេងទៅស្ដាំ (Standard SQL)
SELECT
    full_name,
    IFNULL(phone, 'គ្មានលេខទូរស័ព្ទ')              AS phone_display,
    COALESCE(phone, email, 'គ្មានព័ត៌មានទំនាក់ទំនង') AS primary_contact
FROM customers;

-- 4.2 IF(លក្ខខណ្ឌ, តម្លៃបើពិត, តម្លៃបើមិនពិត) — ខ្លីស្រួលប្រើសម្រាប់លក្ខខណ្ឌ 2 ជម្រើស
SELECT
    product_name,
    stock,
    IF(stock > 0, 'មានក្នុងស្តុក', 'អស់ស្តុក!') AS stock_status
FROM products;

-- 4.3 CASE WHEN ... THEN ... ELSE ... END — សម្រាប់បែងចែកច្រើនលក្ខខណ្ឌ (សំខាន់ខ្លាំងក្នុងការវិភាគទិន្នន័យ!)
SELECT
    full_name,
    salary,
    CASE
        WHEN salary >= 1800 THEN 'កម្រិតខ្ពស់ (Senior / Lead)'
        WHEN salary >= 1000 THEN 'កម្រិតមធ្យម (Mid-Level)'
        ELSE                     'កម្រិតដំបូង (Junior)'
    END AS salary_grade
FROM employees
ORDER BY salary DESC;


-- ============================================================================
-- 📝 លំហាត់អនុវត្តន៍ (Exercises)
-- ============================================================================
-- លំហាត់ 1: បង្ហាញ `order_id`, `order_date` ជាទម្រង់ 'YYYY-MM' (ឧ. '2025-01') ដាក់ឈ្មោះថា `order_month`,
--          និងឈ្មោះថ្ងៃក្នុងសប្ដាហ៍ (`DAYNAME(order_date)`) ពីតារាង `orders`។

-- លំហាត់ 2: ក្នុងតារាង `products` សូមបង្ហាញ `product_name`, `stock`, និងជួរឈរ `restock_alert` ដោយប្រើ CASE WHEN៖
--          - បើ stock = 0         -> 'ត្រូវបញ្ជាទិញបន្ទាន់ (Out of Stock)'
--          - បើ stock < 15        -> 'ជិតអស់ស្តុក (Low Stock)'
--          - ក្រៅពីនេះ             -> 'ស្តុកគ្រប់គ្រាន់ (OK)'

-- លំហាត់ 3: ក្នុងតារាង `order_items` សូមគណនាតម្លៃសរុបពិតប្រាកដនៃជួរនីមួយៗ៖
--          `net_amount = (quantity * unit_price) - discount` រួចបង្គត់ត្រឹម 2 ខ្ទង់ទសភាគ។


-- ============================================================================
-- ✅ ចម្លើយគំរូ (Solutions)
-- ============================================================================
/*
-- ចម្លើយលំហាត់ 1:
SELECT
    order_id,
    DATE_FORMAT(order_date, '%Y-%m') AS order_month,
    DAYNAME(order_date)              AS day_of_week
FROM orders;

-- ចម្លើយលំហាត់ 2:
SELECT
    product_name,
    stock,
    CASE
        WHEN stock = 0  THEN 'ត្រូវបញ្ជាទិញបន្ទាន់ (Out of Stock)'
        WHEN stock < 15 THEN 'ជិតអស់ស្តុក (Low Stock)'
        ELSE                 'ស្តុកគ្រប់គ្រាន់ (OK)'
    END AS restock_alert
FROM products
ORDER BY stock ASC;

-- ចម្លើយលំហាត់ 3:
SELECT
    order_id,
    product_id,
    quantity,
    unit_price,
    discount,
    ROUND((quantity * unit_price) - discount, 2) AS net_amount
FROM order_items;
*/
