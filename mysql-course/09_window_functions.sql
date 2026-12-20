-- ============================================================================
-- មេរៀនទី 09: Window Functions (MySQL 8.0+) — 🔴 Advanced
-- ============================================================================
-- ហេតុអ្វី Window Functions ខ្លាំងម៉្លេះ?
-- • GROUP BY ច្របាច់ជួរជាច្រើនឲ្យរួមតូចមកនៅត្រឹម 1 ជួរក្នុងមួយក្រុម (បាត់ព័ត៌មានលម្អិតតាមជួរ)។
-- • Window Function (`OVER(...)`) គណនាចំណាត់ថ្នាក់ ផលបូកបន្តបន្ទាប់ ឬប្រៀបធៀបជួរមុន/ក្រោយ
--   **ដោយរក្សាជួរដេកដើមទាំងអស់នៅដដែល!**
-- ============================================================================

USE cambodia_shop;

-- ============================================================================
-- ផ្នែកទី 1: ចំណាត់ថ្នាក់ — ROW_NUMBER(), RANK(), DENSE_RANK()
-- ============================================================================
-- ភាពខុសគ្នានៅពេលមានតម្លៃស្មើគ្នា (ឧ. ពិន្ទុ 100, 90, 90, 80):
--   • ROW_NUMBER() : 1, 2, 3, 4  (មិនដែលស្ទួនលេខរៀងឡើយ)
--   • RANK()       : 1, 2, 2, 4  (ស្ទួនលេខ 2 ហើយរំលងលេខ 3!)
--   • DENSE_RANK() : 1, 2, 2, 3  (ស្ទួនលេខ 2 ហើយមិនរំលងលេខ 3 ទេ!)

SELECT
    d.dept_name,
    e.full_name,
    e.salary,
    -- ចំណាត់ថ្នាក់ប្រាក់ខែនៅក្នុងផ្នែកនីមួយៗ (PARTITION BY d.dept_name):
    ROW_NUMBER() OVER (PARTITION BY d.dept_name ORDER BY e.salary DESC) AS row_num,
    RANK()       OVER (PARTITION BY d.dept_name ORDER BY e.salary DESC) AS rnk,
    DENSE_RANK() OVER (PARTITION BY d.dept_name ORDER BY e.salary DESC) AS dense_rnk,
    -- ប្រៀបធៀបប្រាក់ខែគាត់ ជាមួយប្រាក់ខែមធ្យមក្នុងផ្នែករបស់គាត់៖
    ROUND(AVG(e.salary) OVER (PARTITION BY d.dept_name), 2)             AS dept_avg_salary
FROM employees e
INNER JOIN departments d ON e.dept_id = d.dept_id;

-- ============================================================================
-- ផ្នែកទី 2: ដោះស្រាយបញ្ហា "Top N ក្នុងមួយក្រុម" (Top N per Group)
-- ============================================================================
-- សំណួរសម្ភាសន៍ពេញនិយមបំផុត៖ "រកទំនិញថ្លៃបំផុតទាំង 2 មុខ **នៅក្នុងប្រភេទទំនិញ (category) នីមួយៗ**!"
-- ⚠️ ចំណាំ៖ យើងមិនអាចដាក់ Window Function ក្នុង `WHERE` ផ្ទាល់បានទេ ដូច្នេះត្រូវខ្ចប់ក្នុង CTE (`WITH`)៖

WITH ranked_products AS (
    SELECT
        category,
        product_name,
        unit_price,
        DENSE_RANK() OVER (PARTITION BY category ORDER BY unit_price DESC) AS price_rank
    FROM products
)
SELECT category, product_name, unit_price, price_rank
FROM ranked_products
WHERE price_rank <= 2;

-- ============================================================================
-- ផ្នែកទី 3: LAG() និង LEAD() — ប្រៀបធៀបទិន្នន័យជាមួយជួរមុន ឬជួរបន្ទាប់!
-- ============================================================================
-- ប្រើសម្រាប់គណនា **កំណើនចំណូលពីខែមួយទៅខែមួយ (Month-over-Month Growth - MoM%)**!

WITH monthly_sales AS (
    SELECT
        DATE_FORMAT(o.order_date, '%Y-%m')               AS sales_month,
        SUM((oi.quantity * oi.unit_price) - oi.discount) AS revenue
    FROM orders o
    INNER JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.status = 'Completed'
    GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
)
SELECT
    sales_month,
    revenue,
    LAG(revenue, 1)  OVER (ORDER BY sales_month) AS prev_month_revenue,
    LEAD(revenue, 1) OVER (ORDER BY sales_month) AS next_month_revenue,
    ROUND(
        ((revenue - LAG(revenue, 1) OVER (ORDER BY sales_month))
         / LAG(revenue, 1) OVER (ORDER BY sales_month)) * 100,
        2
    ) AS mom_growth_pct
FROM monthly_sales;

-- ============================================================================
-- ផ្នែកទី 4: Running Total & Moving Average (ផលបូកកើនបន្តបន្ទាប់តាមពេលវេលា)
-- ============================================================================
WITH order_revenues AS (
    SELECT
        o.order_id,
        DATE(o.order_date)                               AS order_day,
        SUM((oi.quantity * oi.unit_price) - oi.discount) AS order_amount
    FROM orders o
    INNER JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.status = 'Completed'
    GROUP BY o.order_id, DATE(o.order_date)
)
SELECT
    order_id,
    order_day,
    order_amount,
    -- ផលបូកកើនបន្តបន្ទាប់តាំងពីវិក្កយបត្រទី 1 មកដល់វិក្កយបត្របច្ចុប្បន្ន (Running Total):
    SUM(order_amount) OVER (
        ORDER BY order_day, order_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS cumulative_revenue,
    -- មធ្យមភាគរំកិល 3 វិក្កយបត្រចុងក្រោយ (3-Order Moving Average):
    ROUND(AVG(order_amount) OVER (
        ORDER BY order_day, order_id
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ), 2) AS moving_avg_3_orders
FROM order_revenues;


-- ============================================================================
-- 📝 លំហាត់អនុវត្តន៍ (Exercises)
-- ============================================================================
-- លំហាត់ 1: ដាក់ចំណាត់ថ្នាក់អតិថិជនតាមចំណាយសរុប (`Completed` orders) ដោយប្រើ `DENSE_RANK()`
--          និងគណនាភាគរយនៃចំណាយរបស់អតិថិជនម្នាក់ៗធៀបនឹងចំណូលសរុបរបស់ហាងទាំងមូល
--          (`customer_spend / SUM(customer_spend) OVER () * 100`)។

-- លំហាត់ 2: សម្រាប់អតិថិជនម្នាក់ៗដែលធ្លាប់ទិញច្រើនដង សូមបង្ហាញ `customer_id`, `order_id`, `order_date`,
--          និងថ្ងៃបញ្ជាទិញលើកមុនរបស់គាត់ (`LAG(order_date)`) ព្រមទាំងចំនួនថ្ងៃគម្លាតរវាងការទិញទាំងពីរលើក (`DATEDIFF`)។


-- ============================================================================
-- ✅ ចម្លើយគំរូ (Solutions)
-- ============================================================================
/*
-- ចម្លើយលំហាត់ 1:
WITH customer_totals AS (
    SELECT
        c.customer_id,
        c.full_name,
        SUM((oi.quantity * oi.unit_price) - oi.discount) AS total_spent
    FROM customers c
    INNER JOIN orders o       ON c.customer_id = o.customer_id
    INNER JOIN order_items oi ON o.order_id    = oi.order_id
    WHERE o.status = 'Completed'
    GROUP BY c.customer_id, c.full_name
)
SELECT
    customer_id,
    full_name,
    total_spent,
    DENSE_RANK() OVER (ORDER BY total_spent DESC)                  AS spend_rank,
    ROUND((total_spent / SUM(total_spent) OVER ()) * 100, 2)       AS revenue_share_pct
FROM customer_totals;

-- ចម្លើយលំហាត់ 2:
SELECT
    customer_id,
    order_id,
    DATE(order_date) AS current_order_date,
    DATE(LAG(order_date) OVER (PARTITION BY customer_id ORDER BY order_date)) AS prev_order_date,
    DATEDIFF(
        order_date,
        LAG(order_date) OVER (PARTITION BY customer_id ORDER BY order_date)
    ) AS days_since_last_order
FROM orders
WHERE status = 'Completed'
ORDER BY customer_id, order_date;
*/
