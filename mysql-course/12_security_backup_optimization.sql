-- ============================================================================
-- មេរៀនទី 12: សុវត្ថិភាព (Users/Grants), Backup, Query Optimization & គម្រោងបញ្ចប់វគ្គ — 🔴 Advanced
-- ============================================================================
-- មេរៀនចុងក្រោយនេះបង្រៀនពីរបៀបគ្រប់គ្រង MySQL ក្នុងការងារ Production ពិតប្រាកដ
-- និងមាន **លំហាត់គម្រោងបញ្ចប់វគ្គ (Capstone Challenges)** ចំនួន 5 សំណួរ!
-- ============================================================================

USE cambodia_shop;

-- ============================================================================
-- ផ្នែកទី 1: ការគ្រប់គ្រងអ្នកប្រើប្រាស់ និងសិទ្ធិ (Users, Roles & Privileges - DCL)
-- ============================================================================
-- ⚠️ ច្បាប់សុវត្ថិភាពលេខ 1៖ កុំយកគណនី `root` ទៅដាក់ក្នុងកូដ Backend (Node.js / Python / PHP)!
-- ត្រូវបង្កើត User ដាច់ដោយឡែក ហើយផ្ដល់សិទ្ធិតែអ្វីដែលកម្មវិធីនោះត្រូវការប៉ុណ្ណោះ (Principle of Least Privilege)។

/*
-- [កូដគំរូសម្រាប់ Admin — កុំបាច់រត់បើមិនចង់បង្កើត User ថ្មីលើម៉ាស៊ីនអ្នក]

-- 1. បង្កើត User សម្រាប់អ្នកវិភាគទិន្នន័យ (អានបានតែម្យ៉ាង គ្មានសិទ្ធិលុប ឬកែទិន្នន័យឡើយ!)
CREATE USER IF NOT EXISTS 'analyst_user'@'localhost' IDENTIFIED BY 'StrongPass#2026!';
GRANT SELECT ON cambodia_shop.* TO 'analyst_user'@'localhost';

-- 2. បង្កើត User សម្រាប់ Backend App (អាច SELECT, INSERT, UPDATE, DELETE តែហាម DROP TABLE!)
CREATE USER IF NOT EXISTS 'shop_backend'@'localhost' IDENTIFIED BY 'AppSecret#2026!';
GRANT SELECT, INSERT, UPDATE, DELETE, EXECUTE ON cambodia_shop.* TO 'shop_backend'@'localhost';

-- 3. ពិនិត្យមើលសិទ្ធិ និងដកសិទ្ធិវិញ (REVOKE)
SHOW GRANTS FOR 'analyst_user'@'localhost';
REVOKE SELECT ON cambodia_shop.* FROM 'analyst_user'@'localhost';
DROP USER IF EXISTS 'analyst_user'@'localhost';
*/

-- ============================================================================
-- ផ្នែកទី 2: ការ Backup និង Restore Database (រត់ក្នុង Linux Bash Terminal)
-- ============================================================================
/*
 1. Backup ទាំងរចនាសម្ព័ន្ធតារាង ទាំងទិន្នន័យ ទាំង Procedures/Triggers ទៅជាឯកសារ .sql:
    mysqldump -u root -p --routines --triggers --single-transaction cambodia_shop > backup_cambodia_shop.sql

 2. Backup បង្រួមទំហំជា .sql.gz (សម្រាប់ Database ធំៗ):
    mysqldump -u root -p --single-transaction cambodia_shop | gzip > backup_$(date +%F).sql.gz

 3. Restore ទិន្នន័យត្រឡប់មកវិញ:
    mysql -u root -p cambodia_shop < backup_cambodia_shop.sql
*/

-- ============================================================================
-- ផ្នែកទី 3: ច្បាប់មាសទាំង 7 ដើម្បីសរសេរ MySQL Query ឲ្យលឿនបំផុត (Optimization)
-- ============================================================================

-- ❌ កំហុសទី 1: ប្រើ Function រុំជួរឈរដែលមាន Index នៅក្នុង WHERE (ធ្វើឲ្យ MySQL មិនអាចប្រើ Index បាន!)
-- យឺត (Full Scan):  SELECT * FROM orders WHERE YEAR(order_date) = 2025;
-- ✅ លឿន (Sargable - ប្រើ Range Index បានពេញលេញ):
SELECT order_id, customer_id, order_date
FROM orders
WHERE order_date >= '2025-01-01 00:00:00'
  AND order_date <  '2026-01-01 00:00:00';

-- ❌ កំហុសទី 2: ប្រើ `SELECT *` នៅក្នុង Production App
-- ✅ ល្អ៖ សរសេរតែឈ្មោះជួរឈរដែលត្រូវការ ដើម្បីកាត់បន្ថយ RAM និង Network I/O (និងអាចប្រើ Covering Index បាន)។

-- ❌ កំហុសទី 3: ប្រើ `LIKE '%ពាក្យ%'` (មាន `%` នៅខាងមុខ) លើតារាងរាប់លានជួរ
-- ព្រោះ `%` នៅខាងមុខធ្វើឲ្យ B-Tree Index មិនអាចជួយបាន។
-- ✅ ដំណោះស្រាយ៖ បើត្រូវស្វែងរកអត្ថបទវែងៗ សូមបង្កើត `FULLTEXT INDEX` រួចប្រើ `MATCH(...) AGAINST(...)`!

-- ❌ កំហុសទី 4: Pagination ជ្រៅពេកដោយប្រើ `LIMIT 20 OFFSET 1000000` (MySQL ត្រូវអាន 1,000,020 ជួររួចបោះចោល 1 លានជួរ!)
-- ✅ ដំណោះស្រាយ (Keyset / Cursor Pagination): ចាំលេខ ID ចុងក្រោយនៃទំព័រមុន!
SELECT order_id, order_date, status
FROM orders
WHERE order_id > 5       -- លឿនដូចផ្លេកបន្ទោរ ទោះនៅទំព័រទី 100,000 ក៏ដោយ!
ORDER BY order_id ASC
LIMIT 5;


-- ============================================================================
-- 🏆 គម្រោងបញ្ចប់វគ្គ (Final Capstone Challenges) — សាកល្បងសមត្ថភាពពី Beginner ដល់ Advanced!
-- ============================================================================
-- ចូរសរសេរ SQL Query ឆ្លើយសំណួរអាជីវកម្មទាំង 5 ខាងក្រោមសម្រាប់ម្ចាស់ហាង `cambodia_shop`៖

-- 🎯 សំណួរទី 1 (KPI Dashboard):
-- បង្កើតរបាយការណ៍សង្ខេប 1 ជួរ ដែលបង្ហាញ៖
--   - ចំនួនវិក្កយបត្រជោគជ័យសរុប (`completed_orders`)
--   - ចំណូលសុទ្ធសរុប (`total_net_revenue`)
--   - ប្រាក់ចំណេញដុលសរុប (`total_gross_profit`)
--   - តម្លៃមធ្យមក្នុងមួយវិក្កយបត្រ (`avg_order_value = total_net_revenue / completed_orders`)

-- 🎯 សំណួរទី 2 (Product ABC / Best Sellers):
-- រកទំនិញទាំងអស់ រួមជាមួយចំនួនលក់ដាច់សរុប (`Completed` orders ប៉ុណ្ណោះ, បើមិនដែលលក់ដាច់ឲ្យចេញ 0),
-- ចំណូលសរុប និងដាក់ចំណាត់ថ្នាក់លក់ដាច់បំផុតដោយប្រើ `DENSE_RANK()`។

-- 🎯 សំណួរទី 3 (Customer Retention / Repeat Buyers):
-- រកអតិថិជនណាខ្លះដែលធ្លាប់បញ្ជាទិញជោគជ័យ (`Completed`) **ចាប់ពី 2 ដងឡើងទៅ**
-- បង្ហាញ៖ ឈ្មោះអតិថិជន, ទីក្រុង, ចំនួនដងដែលបានទិញ, ថ្ងៃទិញដំបូងគេ, ថ្ងៃទិញចុងក្រោយគេ, និងចំណាយសរុប។

-- 🎯 សំណួរទី 4 (Salesperson Performance vs Company Average):
-- គណនាចំណូលលក់សរុបរបស់បុគ្គលិកផ្នែកលក់ម្នាក់ៗ (`Completed` orders)
-- រួចបង្ហាញថាតើបុគ្គលិកម្នាក់ៗលក់បាន **លើស ឬ ខ្វះ** ប៉ុន្មានដុល្លារ ធៀបនឹងមធ្យមភាគនៃក្រុមលក់ទាំងមូល!

-- 🎯 សំណួរទី 5 (Payment Method Share %):
-- សម្រាប់វិក្កយបត្រ `Completed` សូមគណនាចំនួនវិក្កយបត្រ ចំណូលសរុប និង **ភាគរយនៃចំណូល (%)**
-- តាមមធ្យោបាយបង់ប្រាក់នីមួយៗ (`KHQR`, `ABA Pay`, `Cash`, `Wing`...)។


-- ============================================================================
-- ✅ ចម្លើយគម្រោងបញ្ចប់វគ្គ (Capstone Solutions)
-- ============================================================================

-- ចម្លើយសំណួរទី 1:
SELECT
    COUNT(DISTINCT o.order_id)                                                  AS completed_orders,
    SUM((oi.quantity * oi.unit_price) - oi.discount)                            AS total_net_revenue,
    SUM((oi.quantity * (oi.unit_price - p.cost_price)) - oi.discount)           AS total_gross_profit,
    ROUND(
        SUM((oi.quantity * oi.unit_price) - oi.discount) / COUNT(DISTINCT o.order_id),
        2
    )                                                                           AS avg_order_value
FROM orders o
INNER JOIN order_items oi ON o.order_id    = oi.order_id
INNER JOIN products p     ON oi.product_id = p.product_id
WHERE o.status = 'Completed';

-- ចម្លើយសំណួរទី 2:
-- ចំណាំ៖ យើងទាញយកតែ Completed order_items ជាមុន រួចចាំ LEFT JOIN ពី products
-- ដើម្បីឲ្យទំនិញដែលមិនដែលលក់ (ឬធ្លាប់មានតែក្នុង Cancelled/Pending) បង្ហាញ 0 បានត្រឹមត្រូវ 100%!
WITH product_sales AS (
    SELECT
        p.product_id,
        p.product_name,
        p.category,
        IFNULL(SUM(valid_sales.quantity), 0)    AS units_sold,
        IFNULL(SUM(valid_sales.net_amount), 0)  AS net_revenue
    FROM products p
    LEFT JOIN (
        SELECT
            oi.product_id,
            oi.quantity,
            (oi.quantity * oi.unit_price) - oi.discount AS net_amount
        FROM order_items oi
        INNER JOIN orders o ON oi.order_id = o.order_id
        WHERE o.status = 'Completed'
    ) AS valid_sales ON p.product_id = valid_sales.product_id
    GROUP BY p.product_id, p.product_name, p.category
)
SELECT
    product_id,
    product_name,
    category,
    units_sold,
    net_revenue,
    DENSE_RANK() OVER (ORDER BY net_revenue DESC) AS revenue_rank
FROM product_sales;

-- ចម្លើយសំណួរទី 3:
SELECT
    c.customer_id,
    c.full_name,
    c.city,
    COUNT(DISTINCT o.order_id)                       AS total_completed_orders,
    MIN(DATE(o.order_date))                          AS first_order_date,
    MAX(DATE(o.order_date))                          AS last_order_date,
    SUM((oi.quantity * oi.unit_price) - oi.discount) AS total_spent
FROM customers c
INNER JOIN orders o       ON c.customer_id = o.customer_id
INNER JOIN order_items oi ON o.order_id    = oi.order_id
WHERE o.status = 'Completed'
GROUP BY c.customer_id, c.full_name, c.city
HAVING COUNT(DISTINCT o.order_id) >= 2
ORDER BY total_spent DESC;

-- ចម្លើយសំណួរទី 4:
WITH rep_sales AS (
    SELECT
        e.emp_id,
        e.full_name,
        COUNT(DISTINCT o.order_id)                       AS orders_closed,
        SUM((oi.quantity * oi.unit_price) - oi.discount) AS rep_revenue
    FROM employees e
    INNER JOIN orders o       ON e.emp_id   = o.emp_id
    INNER JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.status = 'Completed'
    GROUP BY e.emp_id, e.full_name
)
SELECT
    emp_id,
    full_name,
    orders_closed,
    rep_revenue,
    ROUND(AVG(rep_revenue) OVER (), 2)                   AS team_avg_revenue,
    ROUND(rep_revenue - AVG(rep_revenue) OVER (), 2)     AS diff_from_avg
FROM rep_sales
ORDER BY rep_revenue DESC;

-- ចម្លើយសំណួរទី 5:
WITH payment_stats AS (
    SELECT
        o.payment_method,
        COUNT(DISTINCT o.order_id)                       AS order_count,
        SUM((oi.quantity * oi.unit_price) - oi.discount) AS revenue
    FROM orders o
    INNER JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.status = 'Completed'
    GROUP BY o.payment_method
)
SELECT
    payment_method,
    order_count,
    revenue,
    ROUND((revenue / SUM(revenue) OVER ()) * 100, 2) AS revenue_share_pct
FROM payment_stats
ORDER BY revenue DESC;
