-- ============================================================================
-- មេរៀនទី 07: Subqueries & CTE (WITH / WITH RECURSIVE) — 🟡 Intermediate
-- ============================================================================
-- នៅពេលសំណួរស្មុគស្មាញដែលមិនអាចដោះស្រាយក្នុង 1 ជំហានបាន យើងប្រើ៖
--   1. Subquery : Query តូចនៅខាងក្នុង Query ធំ
--   2. CTE (Common Table Expression - WITH) : តារាងបណ្ដោះអាសន្នដែលធ្វើឲ្យកូដស្អាត ស្រួលអាន!
-- ============================================================================

USE cambodia_shop;

-- ============================================================================
-- ផ្នែកទី 1: Scalar Subquery (Subquery ដែលបញ្ចេញតម្លៃតែ 1 គត់)
-- ============================================================================
-- រកបុគ្គលិកណាខ្លះដែលមានប្រាក់ខែ **ខ្ពស់ជាងប្រាក់ខែមធ្យម** របស់ក្រុមហ៊ុនទាំងមូល៖
SELECT
    emp_id,
    full_name,
    salary,
    ROUND((SELECT AVG(salary) FROM employees), 2) AS company_avg_salary
FROM employees
WHERE salary > (SELECT AVG(salary) FROM employees)
ORDER BY salary DESC;

-- ============================================================================
-- ផ្នែកទី 2: Subquery ជាមួយ IN និង EXISTS (Correlated Subquery)
-- ============================================================================
-- 💡 តិចនិក Performance:
--   • `EXISTS` តែងតែមានសុវត្ថិភាពជាង `NOT IN` (ព្រោះបើ `NOT IN` ជួបតម្លៃ `NULL` តែមួយ វានឹងបញ្ចេញ 0 rows!)
--   • `EXISTS` ឈប់ស្វែងរកភ្លាមៗនៅពេលរកឃើញជួរត្រូវលក្ខខណ្ឌទី 1 (លឿនណាស់សម្រាប់តារាងធំ!)

-- រកអតិថិជនដែលធ្លាប់ទិញទំនិញក្នុងក្រុម 'Electronics' យ៉ាងតិច 1 ដង៖
SELECT c.customer_id, c.full_name, c.city
FROM customers c
WHERE EXISTS (
    SELECT 1
    FROM orders o
    INNER JOIN order_items oi ON o.order_id    = oi.order_id
    INNER JOIN products p     ON oi.product_id = p.product_id
    WHERE o.customer_id = c.customer_id
      AND o.status = 'Completed'
      AND p.category = 'Electronics'
);

-- ============================================================================
-- ផ្នែកទី 3: CTE (WITH ...) — របៀបសរសេរ SQL ទំនើប (MySQL 8.0+)
-- ============================================================================
-- ជំនួសឲ្យការដាក់ Subquery ត្រួតលើគ្នាច្រើនជាន់ពិបាកអាន យើងប្រើ `WITH` បំបែកជាជំហានៗ៖
-- ឧទាហរណ៍៖ បែងចែកកម្រិតអតិថិជន (VIP, Regular, New) ផ្អែកលើចំណាយសរុបរបស់ពួកគាត់

WITH customer_spending AS (
    -- ជំហានទី 1: គណនាចំណាយសរុបរបស់អតិថិជនម្នាក់ៗ
    SELECT
        c.customer_id,
        c.full_name,
        c.city,
        COUNT(DISTINCT o.order_id)                                  AS total_orders,
        IFNULL(SUM((oi.quantity * oi.unit_price) - oi.discount), 0) AS lifetime_value
    FROM customers c
    LEFT JOIN orders o       ON c.customer_id = o.customer_id AND o.status = 'Completed'
    LEFT JOIN order_items oi ON o.order_id    = oi.order_id
    GROUP BY c.customer_id, c.full_name, c.city
),
customer_segments AS (
    -- ជំហានទី 2: ដាក់ចំណាត់ថ្នាក់តាម lifetime_value
    SELECT
        *,
        CASE
            WHEN lifetime_value >= 500 THEN '🌟 VIP Customer'
            WHEN lifetime_value > 0    THEN '🛍️ Regular Customer'
            ELSE                            '🆕 Inactive / New'
        END AS segment
    FROM customer_spending
)
-- ជំហានទី 3: ទាញយកលទ្ធផលចុងក្រោយ
SELECT *
FROM customer_segments
ORDER BY lifetime_value DESC;

-- ============================================================================
-- ផ្នែកទី 4: Recursive CTE (WITH RECURSIVE) — សម្រាប់រចនាសម្ព័ន្ធឋានានុក្រម ឬស៊េរីកាលបរិច្ឆេទ
-- ============================================================================
-- ឧទាហរណ៍ 4.1: បង្ហាញមែកធាងឋានានុក្រមបុគ្គលិក (Organization Chart) ពី CEO ចុះក្រោមគ្រប់ជាន់ថ្នាក់!
WITH RECURSIVE org_chart AS (
    -- Base Case: ចាប់ផ្ដើមពីប្រធានធំបង្អស់ (manager_id IS NULL)
    SELECT
        emp_id,
        full_name,
        manager_id,
        1 AS level,
        CAST(full_name AS CHAR(500)) AS reporting_path
    FROM employees
    WHERE manager_id IS NULL

    UNION ALL

    -- Recursive Step: រកកូនចៅបន្តបន្ទាប់
    SELECT
        e.emp_id,
        e.full_name,
        e.manager_id,
        oc.level + 1,
        CONCAT(oc.reporting_path, ' ➔ ', e.full_name)
    FROM employees e
    INNER JOIN org_chart oc ON e.manager_id = oc.emp_id
)
SELECT
    level,
    CONCAT(REPEAT('   ', level - 1), '└─ ', full_name) AS hierarchy_tree,
    reporting_path
FROM org_chart
ORDER BY reporting_path;


-- ============================================================================
-- 📝 លំហាត់អនុវត្តន៍ (Exercises)
-- ============================================================================
-- លំហាត់ 1: ប្រើ Subquery ដើម្បីរកទំនិញណាដែលមានតម្លៃលក់ (`unit_price`) ថ្លៃជាងតម្លៃមធ្យមនៃទំនិញទាំងអស់។

-- លំហាត់ 2: ប្រើ CTE (`WITH`) ដើម្បី៖
--          1) គណនាតម្លៃសរុបនៃវិក្កយបត្រ `Completed` នីមួយៗ (`order_totals`)
--          2) រកតែវិក្កយបត្រណាដែលមានតម្លៃខ្ពស់ជាង "មធ្យមភាគនៃតម្លៃវិក្កយបត្រទាំងអស់"។

-- លំហាត់ 3: ប្រើ `WITH RECURSIVE` បង្កើតតារាងកាលបរិច្ឆេទពីថ្ងៃ `'2025-01-01'` ដល់ `'2025-01-07'`
--          (តិចនិកនេះសំខាន់ខ្លាំងណាស់ពេលធ្វើរបាយការណ៍ប្រចាំថ្ងៃ ដើម្បីកុំឲ្យបាត់ថ្ងៃណាដែលលក់បាន $0!)។


-- ============================================================================
-- ✅ ចម្លើយគំរូ (Solutions)
-- ============================================================================
/*
-- ចម្លើយលំហាត់ 1:
SELECT product_id, product_name, category, unit_price
FROM products
WHERE unit_price > (SELECT AVG(unit_price) FROM products)
ORDER BY unit_price DESC;

-- ចម្លើយលំហាត់ 2:
WITH order_totals AS (
    SELECT
        o.order_id,
        o.customer_id,
        o.order_date,
        SUM((oi.quantity * oi.unit_price) - oi.discount) AS total_amount
    FROM orders o
    INNER JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.status = 'Completed'
    GROUP BY o.order_id, o.customer_id, o.order_date
)
SELECT *
FROM order_totals
WHERE total_amount > (SELECT AVG(total_amount) FROM order_totals)
ORDER BY total_amount DESC;

-- ចម្លើយលំហាត់ 3:
WITH RECURSIVE date_series AS (
    SELECT CAST('2025-01-01' AS DATE) AS report_date
    UNION ALL
    SELECT DATE_ADD(report_date, INTERVAL 1 DAY)
    FROM date_series
    WHERE report_date < '2025-01-07'
)
SELECT
    ds.report_date,
    COUNT(o.order_id) AS orders_count
FROM date_series ds
LEFT JOIN orders o ON DATE(o.order_date) = ds.report_date
GROUP BY ds.report_date
ORDER BY ds.report_date;
*/
