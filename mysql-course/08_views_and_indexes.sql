-- ============================================================================
-- មេរៀនទី 08: Views, Indexes និងការអាន EXPLAIN — 🟡 Intermediate
-- ============================================================================
-- • VIEW  : "តារាងនិម្មិត (Virtual Table)" ដែលរក្សាទុក Query វែងៗឲ្យងាយហៅប្រើឡើងវិញ និងលាក់ជួរឈរសម្ងាត់
-- • INDEX : "មាតិកាសៀវភៅ (B-Tree)" ដែលជួយឲ្យ MySQL ស្វែងរកទិន្នន័យលឿនជាងមុនរាប់រយដង!
-- ============================================================================

USE cambodia_shop;

-- ============================================================================
-- ផ្នែកទី 1: VIEWS (តារាងនិម្មិត)
-- ============================================================================
-- 1.1 បង្កើត View សម្រាប់របាយការណ៍វិក្កយបត្រពេញលេញ (ដើម្បីកុំឲ្យសរសេរ JOIN 4 តារាងដដែលៗរាល់ថ្ងៃ!)
CREATE OR REPLACE VIEW vw_completed_sales AS
SELECT
    o.order_id,
    o.order_date,
    c.customer_id,
    c.full_name                                       AS customer_name,
    c.city,
    e.full_name                                       AS sales_rep,
    p.product_id,
    p.product_name,
    p.category,
    oi.quantity,
    oi.unit_price,
    oi.discount,
    (oi.quantity * oi.unit_price) - oi.discount       AS net_amount,
    (oi.quantity * (oi.unit_price - p.cost_price)) - oi.discount AS profit_amount
FROM orders o
INNER JOIN customers c    ON o.customer_id = c.customer_id
LEFT  JOIN employees e    ON o.emp_id      = e.emp_id
INNER JOIN order_items oi ON o.order_id    = oi.order_id
INNER JOIN products p     ON oi.product_id = p.product_id
WHERE o.status = 'Completed';

-- ឥឡូវយើងអាច Query ពី View នោះដូចតារាងធម្មតាបេះបិទ!
SELECT
    city,
    SUM(net_amount)    AS total_revenue,
    SUM(profit_amount) AS total_profit
FROM vw_completed_sales
GROUP BY city
ORDER BY total_revenue DESC;

-- 1.2 បង្កើត View សម្រាប់លាក់ទិន្នន័យសម្ងាត់ (ឧ. លាក់ប្រាក់ខែបុគ្គលិកពីបុគ្គលិកទូទៅ)
CREATE OR REPLACE VIEW vw_employee_directory AS
SELECT
    e.emp_id,
    e.full_name,
    e.gender,
    d.dept_name,
    d.location
FROM employees e
LEFT JOIN departments d ON e.dept_id = d.dept_id
WHERE e.is_active = TRUE;

SELECT * FROM vw_employee_directory;

-- ============================================================================
-- ផ្នែកទី 2: INDEXES — គន្លឹះធ្វើឲ្យ Database ដើរលឿនដូចហោះ!
-- ============================================================================
/*
 តើ Index ដំណើរការយ៉ាងដូចម្ដេច?
 - បើគ្មាន Index: MySQL ត្រូវឆែកមើលម្ដងមួយជួរតាំងពីដើមដល់ចប់ (Full Table Scan -> `type: ALL`)។
   បើមាន 10 លានជួរ គឺយឺតខ្លាំងណាស់!
 - បើមាន Index (B+Tree): MySQL លោតទៅរកទីតាំងទិន្នន័យផ្ទាល់ភ្លាមៗ (`type: ref` ឬ `range` ឬ `const`)។

 ⚠️ គុណវិបត្តិបើដាក់ Index ច្រើនជ្រុល៖
 - ស៊ីទំហំ Disk បន្ថែម និងធ្វើឲ្យការ INSERT / UPDATE / DELETE យឺតជាងមុនបន្តិច (ព្រោះត្រូវ Update មាតិកាផង)។
 - ដូច្នេះ គួរដាក់ Index តែលើជួរឈរដែលប្រើញឹកញាប់ក្នុង `WHERE`, `JOIN`, និង `ORDER BY` ប៉ុណ្ណោះ!
*/

-- មើល Index ដែលមានស្រាប់លើតារាង orders (Primary Key និង Foreign Keys មាន Index ស្វ័យប្រវត្តិក្នុង InnoDB):
SHOW INDEX FROM orders;

-- 2.1 ពិនិត្យផែនការស្វែងរករបស់ MySQL មុនដាក់ Index ដោយប្រើ EXPLAIN
EXPLAIN SELECT * FROM customers WHERE city = 'Phnom Penh';
-- សង្កេតមើលជួរឈរ `type`: វាបង្ហាញ `ALL` (Full Table Scan) និង `rows: 10`!

-- 2.2 បង្កើត Single-Column Index លើ `city`
CREATE INDEX idx_customers_city ON customers(city);

-- ពិនិត្យ EXPLAIN ម្ដងទៀតក្រោយបង្កើត Index៖
EXPLAIN SELECT * FROM customers WHERE city = 'Phnom Penh';
-- ឥឡូវ `type` ប្ដូរទៅជា `ref` ហើយ `key` ប្រើ `idx_customers_city` (អានតែជួរ Phnom Penh ប៉ុណ្ណោះ)!

-- 2.3 Composite Index (Index រួមគ្នាច្រើនជួរឈរ) និងច្បាប់ "Leftmost Prefix Rule"
-- សម្រាប់ Query ដែលតែងតែ Filter តាម `status` និង `order_date`:
CREATE INDEX idx_orders_status_date ON orders(status, order_date);
-- 📌 Leftmost Prefix Rule:
-- Index `(status, order_date)` អាចជួយពន្លឿន៖
--   ✅ WHERE status = 'Completed'
--   ✅ WHERE status = 'Completed' AND order_date >= '2025-03-01'
--   ❌ ប៉ុន្តែវា **មិនជួយ** `WHERE order_date >= '2025-03-01'` តែឯងដោយគ្មាន `status` នោះទេ!

-- 2.4 EXPLAIN ANALYZE (MySQL 8.0.18+) — រត់ Query ពិត និងវាស់ពេលវេលាជា Milliseconds ពិតៗ!
EXPLAIN ANALYZE
SELECT order_id, customer_id, order_date
FROM orders
WHERE status = 'Completed' AND order_date >= '2025-03-01';


-- ============================================================================
-- 📝 លំហាត់អនុវត្តន៍ (Exercises)
-- ============================================================================
-- លំហាត់ 1: បង្កើត View ឈ្មោះ `vw_product_profitability` ដែលបង្ហាញ៖
--          `product_id`, `product_name`, `category`, `cost_price`, `unit_price`,
--          `unit_profit` (unit_price - cost_price), និង `stock`។
--          រួច Query ចេញពី View នោះដើម្បីរកទំនិញ 3 មុខដែលចំណេញច្រើនជាងគេក្នុង 1 ឯកតា។

-- លំហាត់ 2: បង្កើត Composite Index ឈ្មោះ `idx_products_cat_price` នៅលើតារាង `products`
--          សម្រាប់ជួរឈរ `(category, unit_price)` រួចប្រើ `EXPLAIN` ដើម្បីផ្ទៀងផ្ទាត់ Query៖
--          `SELECT product_name, unit_price FROM products WHERE category = 'Electronics' ORDER BY unit_price;`


-- ============================================================================
-- ✅ ចម្លើយគំរូ (Solutions)
-- ============================================================================
/*
-- ចម្លើយលំហាត់ 1:
CREATE OR REPLACE VIEW vw_product_profitability AS
SELECT
    product_id,
    product_name,
    category,
    cost_price,
    unit_price,
    (unit_price - cost_price) AS unit_profit,
    stock
FROM products;

SELECT * FROM vw_product_profitability
ORDER BY unit_profit DESC
LIMIT 3;

-- ចម្លើយលំហាត់ 2:
CREATE INDEX idx_products_cat_price ON products(category, unit_price);

EXPLAIN
SELECT product_name, unit_price
FROM products
WHERE category = 'Electronics'
ORDER BY unit_price;
*/
