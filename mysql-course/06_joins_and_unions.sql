-- ============================================================================
-- មេរៀនទី 06: ការភ្ជាប់តារាងច្រើនបញ្ចូលគ្នា (JOINs & UNION) — 🟡 Intermediate
-- ============================================================================
-- នៅក្នុង Relational Database ទិន្នន័យត្រូវបានបំបែកដាក់តាមតារាងផ្សេងៗគ្នាដើម្បីកុំឲ្យស្ទួន (Normalization)។
-- JOIN គឺជាស្ពានភ្ជាប់តារាងទាំងនោះមកវិញតាមរយៈ Primary Key និង Foreign Key!
-- ============================================================================

USE cambodia_shop;

-- ============================================================================
-- ផ្នែកទី 1: INNER JOIN — យកតែទិន្នន័យដែលមានគូត្រូវគ្នាទាំងសងខាងប៉ុណ្ណោះ
-- ============================================================================
-- ចំណាំ៖ បុគ្គលិក 'Touch Sambath' (dept_id = NULL) និងផ្នែក 'Marketing' (គ្មានបុគ្គលិក)
-- នឹង **មិនបង្ហាញ** ក្នុង INNER JOIN ទេ!

SELECT
    e.emp_id,
    e.full_name,
    d.dept_name,
    d.location,
    e.salary
FROM employees e
INNER JOIN departments d ON e.dept_id = d.dept_id;

-- ============================================================================
-- ផ្នែកទី 2: LEFT JOIN (ប្រើញឹកញាប់បំផុតក្នុងការងារពិត!)
-- ============================================================================
-- រក្សាទិន្នន័យតារាងខាងឆ្វេង (LEFT) **ទាំងអស់** ទោះបីតារាងខាងស្ដាំគ្មានគូត្រូវគ្នាក៏ដោយ (បង្ហាញ NULL)។

-- 2.1 បង្ហាញផ្នែកទាំងអស់ និងចំនួនបុគ្គលិកក្នុងផ្នែកនីមួយៗ (រួមទាំង Marketing ដែលមាន 0 នាក់!)
-- ⚠️ តិចនិកសំខាន់៖ ត្រូវប្រើ COUNT(e.emp_id) មិនមែន COUNT(*) ទេ! (ព្រោះ COUNT(*) នឹងរាប់ជួរ NULL ជា 1!)
SELECT
    d.dept_id,
    d.dept_name,
    COUNT(e.emp_id)            AS emp_count,
    IFNULL(SUM(e.salary), 0)   AS total_payroll
FROM departments d
LEFT JOIN employees e ON d.dept_id = e.dept_id
GROUP BY d.dept_id, d.dept_name
ORDER BY emp_count DESC;

-- 2.2 Anti-Join Pattern (LEFT JOIN ... WHERE right.id IS NULL)
-- សំណួរពេញនិយមពេលសម្ភាសន៍ការងារ៖ "រកទំនិញណាខ្លះដែល **មិនដែលលក់ដាច់សោះ**?"
SELECT
    p.product_id,
    p.product_name,
    p.category,
    p.unit_price,
    p.stock
FROM products p
LEFT JOIN order_items oi ON p.product_id = oi.product_id
WHERE oi.order_item_id IS NULL;

-- ============================================================================
-- ផ្នែកទី 3: ការភ្ជាប់តារាង 3 ទៅ 4 ក្នុងពេលតែមួយ (Multi-Table JOIN)
-- ============================================================================
-- របាយការណ៍លក់ពេញលេញ៖ វិក្កយបត្រ + ឈ្មោះអតិថិជន + ឈ្មោះបុគ្គលិកលក់ + ទឹកប្រាក់សរុប
SELECT
    o.order_id,
    DATE_FORMAT(o.order_date, '%Y-%m-%d')       AS order_date,
    c.full_name                                 AS customer_name,
    c.city,
    e.full_name                                 AS sales_rep,
    o.payment_method,
    SUM((oi.quantity * oi.unit_price) - oi.discount) AS total_amount
FROM orders o
INNER JOIN customers c    ON o.customer_id = c.customer_id
LEFT  JOIN employees e    ON o.emp_id      = e.emp_id
INNER JOIN order_items oi ON o.order_id    = oi.order_id
WHERE o.status = 'Completed'
GROUP BY o.order_id, o.order_date, c.full_name, c.city, e.full_name, o.payment_method
ORDER BY total_amount DESC;

-- ============================================================================
-- ផ្នែកទី 4: Self-Join — តារាងភ្ជាប់ជាមួយខ្លួនឯង!
-- ============================================================================
-- ក្នុងតារាង `employees` មាន `manager_id` ដែលយោងទៅរក `emp_id` ក្នុងតារាងដដែល។
-- យើងប្រើ LEFT JOIN ដើម្បីបង្ហាញឈ្មោះបុគ្គលិក រួមជាមួយឈ្មោះប្រធានផ្ទាល់របស់គាត់៖
SELECT
    emp.emp_id,
    emp.full_name                           AS employee_name,
    IFNULL(mgr.full_name, '👑 នាយកប្រតិបត្តិ (CEO)') AS manager_name
FROM employees emp
LEFT JOIN employees mgr ON emp.manager_id = mgr.emp_id;

-- ============================================================================
-- ផ្នែកទី 5: UNION / UNION ALL និងការធ្វើ FULL OUTER JOIN ក្នុង MySQL
-- ============================================================================
-- • UNION     : ផ្គុំលទ្ធផលពីរ SELECT បញ្ចូលគ្នា ហើយលុបជួរស្ទួនចេញ
-- • UNION ALL : ផ្គុំលទ្ធផលបញ្ចូលគ្នាទាំងអស់ ដោយមិនចំណាយពេលឆែកលុបជួរស្ទួន (លឿនជាង!)

-- 💡 MySQL មិនមានពាក្យបញ្ជា `FULL OUTER JOIN` ផ្ទាល់ទេ ប៉ុន្តែយើងអាចបង្កើតវាបានយ៉ាងងាយ
-- ដោយយក៖ (LEFT JOIN) UNION (RIGHT JOIN ដែលខាងឆ្វេង IS NULL)!
SELECT e.full_name, d.dept_name
FROM employees e
LEFT JOIN departments d ON e.dept_id = d.dept_id
UNION ALL
SELECT e.full_name, d.dept_name
FROM employees e
RIGHT JOIN departments d ON e.dept_id = d.dept_id
WHERE e.emp_id IS NULL;


-- ============================================================================
-- 📝 លំហាត់អនុវត្តន៍ (Exercises)
-- ============================================================================
-- លំហាត់ 1: រកអតិថិជនណាខ្លះដែល **មិនទាន់ដែលបញ្ជាទិញទំនិញសោះ** (ប្រើ LEFT JOIN + IS NULL)។

-- លំហាត់ 2: គណនាចំណូលសរុប (`Completed` orders ប៉ុណ្ណោះ) និងប្រាក់ចំណេញដុលសរុប
--          `gross_profit = SUM((oi.quantity * (oi.unit_price - p.cost_price)) - oi.discount)`
--          តាមប្រភេទទំនិញ (`p.category`) ដោយតម្រៀបតាមប្រាក់ចំណេញពីខ្ពស់ទៅទាប។

-- លំហាត់ 3: រក Top 3 បុគ្គលិកផ្នែកលក់ ដែលរកចំណូល (`Completed` orders) បានច្រើនជាងគេឲ្យក្រុមហ៊ុន។


-- ============================================================================
-- ✅ ចម្លើយគំរូ (Solutions)
-- ============================================================================
/*
-- ចម្លើយលំហាត់ 1:
SELECT c.customer_id, c.full_name, c.city, c.joined_at
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;

-- ចម្លើយលំហាត់ 2:
SELECT
    p.category,
    SUM(oi.quantity)                                                AS units_sold,
    SUM((oi.quantity * oi.unit_price) - oi.discount)                AS net_revenue,
    SUM((oi.quantity * (oi.unit_price - p.cost_price)) - oi.discount) AS gross_profit
FROM orders o
INNER JOIN order_items oi ON o.order_id   = oi.order_id
INNER JOIN products p     ON oi.product_id = p.product_id
WHERE o.status = 'Completed'
GROUP BY p.category
ORDER BY gross_profit DESC;

-- ចម្លើយលំហាត់ 3:
SELECT
    e.emp_id,
    e.full_name,
    COUNT(DISTINCT o.order_id)                       AS completed_orders,
    SUM((oi.quantity * oi.unit_price) - oi.discount) AS total_sales_revenue
FROM employees e
INNER JOIN orders o       ON e.emp_id   = o.emp_id
INNER JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.status = 'Completed'
GROUP BY e.emp_id, e.full_name
ORDER BY total_sales_revenue DESC
LIMIT 3;
*/
