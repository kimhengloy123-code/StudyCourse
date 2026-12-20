-- ============================================================================
-- មេរៀនទី 10: Stored Procedures, Functions & Triggers — 🔴 Advanced
-- ============================================================================
-- នៅក្នុង MySQL យើងអាចសរសេរ Business Logic ទុកនៅក្នុង Database Server ផ្ទាល់៖
--   1. Stored Function  : គណនាហើយបញ្ចេញតម្លៃ 1 យកទៅប្រើក្នុង SELECT បាន
--   2. Stored Procedure : បណ្ដុំពាក្យបញ្ជា SQL ច្រើនជំហាន (អាចមាន IN/OUT parameters, IF, LOOP)
--   3. Trigger          : កូដដែលដើរដោយស្វ័យប្រវត្តិនៅពេលមាន INSERT, UPDATE, ឬ DELETE!
--
-- 💡 ហេតុអ្វីត្រូវប្រើ `DELIMITER $$`?
-- ធម្មតា MySQL ប្រើ `;` ជាសញ្ញាបញ្ចប់ពាក្យបញ្ជា។ នៅក្នុង Procedure/Trigger មាន `;` ជាច្រើនជួរ
-- ដូច្នេះយើងត្រូវប្ដូរសញ្ញាបញ្ចប់បណ្ដោះអាសន្នទៅជា `$$` សិន រួចចាំប្ដូរមក `;` វិញ!
-- ============================================================================

USE cambodia_shop;

-- ============================================================================
-- ផ្នែកទី 1: Stored Function (CREATE FUNCTION)
-- ============================================================================
-- ចំណាំសម្រាប់ MySQL 8: បើអ្នកមិនមែនប្រើគណនី root ហើយជួប Error 1418 ពេលបង្កើត Function
-- សូមឲ្យ Admin បើក៖ SET GLOBAL log_bin_trust_function_creators = 1;
-- បង្កើត Function `fn_order_total(p_order_id)` ដើម្បីគណនាទឹកប្រាក់សរុបនៃវិក្កយបត្រណាមួយ៖

DROP FUNCTION IF EXISTS fn_order_total;

DELIMITER $$
CREATE FUNCTION fn_order_total(p_order_id INT)
RETURNS DECIMAL(12, 2)
READS SQL DATA
BEGIN
    DECLARE v_total DECIMAL(12, 2);

    SELECT IFNULL(SUM((quantity * unit_price) - discount), 0.00)
    INTO v_total
    FROM order_items
    WHERE order_id = p_order_id;

    RETURN v_total;
END$$
DELIMITER ;

-- សាកហៅប្រើ Function នៅក្នុង SELECT ដូច Built-in Function ដែរ!
SELECT
    order_id,
    customer_id,
    status,
    fn_order_total(order_id) AS calculated_total
FROM orders
LIMIT 6;

-- ============================================================================
-- ផ្នែកទី 2: Stored Procedure (CREATE PROCEDURE)
-- ============================================================================
-- បង្កើត Procedure សម្រាប់ទាញរបាយការណ៍លក់តាមចន្លោះថ្ងៃ និងបញ្ចេញចំណូលសរុបតាម OUT parameter៖

DROP PROCEDURE IF EXISTS sp_sales_summary_by_date;

DELIMITER $$
CREATE PROCEDURE sp_sales_summary_by_date(
    IN  p_start_date DATE,
    IN  p_end_date   DATE,
    OUT p_grand_total DECIMAL(12, 2)
)
BEGIN
    -- 1) គណនាចំណូលសរុបដាក់ចូលក្នុង OUT parameter
    SELECT IFNULL(SUM((oi.quantity * oi.unit_price) - oi.discount), 0.00)
    INTO p_grand_total
    FROM orders o
    INNER JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.status = 'Completed'
      AND DATE(o.order_date) BETWEEN p_start_date AND p_end_date;

    -- 2) បង្ហាញតារាងលម្អិតតាមប្រភេទទំនិញក្នុងចន្លោះថ្ងៃនោះ
    SELECT
        p.category,
        COUNT(DISTINCT o.order_id)                       AS orders_count,
        SUM(oi.quantity)                                 AS units_sold,
        SUM((oi.quantity * oi.unit_price) - oi.discount) AS category_revenue
    FROM orders o
    INNER JOIN order_items oi ON o.order_id    = oi.order_id
    INNER JOIN products p     ON oi.product_id = p.product_id
    WHERE o.status = 'Completed'
      AND DATE(o.order_date) BETWEEN p_start_date AND p_end_date
    GROUP BY p.category
    ORDER BY category_revenue DESC;
END$$
DELIMITER ;

-- របៀបហៅប្រើ Stored Procedure ដោយប្រើ CALL និង Session Variable (@total):
CALL sp_sales_summary_by_date('2025-01-01', '2025-03-31', @q1_revenue);
SELECT @q1_revenue AS q1_2025_total_revenue;

-- ============================================================================
-- ផ្នែកទី 3: Triggers — កូដស្វ័យប្រវត្តិ (Audit Log & ការពារស្តុក!)
-- ============================================================================
-- នៅក្នុង Trigger យើងមាន Keyword ពិសេស 2៖
--   • `OLD.column` : តម្លៃចាស់មុនពេលកែប្រែ ឬមុនលុប (មានក្នុង UPDATE និង DELETE)
--   • `NEW.column` : តម្លៃថ្មីដែលកំពុងបញ្ចូល ឬកែប្រែ (មានក្នុង INSERT និង UPDATE)

-- 3.1 Trigger កត់ត្រាប្រវត្តិកែប្រែតម្លៃទំនិញ (Audit Log) ដោយស្វ័យប្រវត្តិ!
DROP TRIGGER IF EXISTS trg_products_price_audit;

DELIMITER $$
CREATE TRIGGER trg_products_price_audit
AFTER UPDATE ON products
FOR EACH ROW
BEGIN
    -- កត់ត្រាទុកតែនៅពេលដែលតម្លៃលក់ (unit_price) មានការផ្លាស់ប្ដូរប៉ុណ្ណោះ
    IF OLD.unit_price <> NEW.unit_price THEN
        INSERT INTO audit_logs (table_name, action, record_id, details)
        VALUES (
            'products',
            'PRICE_CHANGE',
            NEW.product_id,
            CONCAT('កែតម្លៃ "', NEW.product_name, '" ពី $', OLD.unit_price, ' ទៅ $', NEW.unit_price)
        );
    END IF;
END$$
DELIMITER ;

-- សាកល្បងកែតម្លៃទំនិញលេខ 3 ដើម្បីមើលថា Trigger ដើរឬអត់៖
UPDATE products SET unit_price = 49.00 WHERE product_id = 3;
SELECT * FROM audit_logs;
-- កែតម្លៃត្រឡប់មកដើមវិញ ($45.50):
UPDATE products SET unit_price = 45.50 WHERE product_id = 3;
SELECT * FROM audit_logs;

-- 3.2 BEFORE INSERT Trigger — ត្រួតពិនិត្យស្តុកមុនអនុញ្ញាតឲ្យលក់ (SIGNAL SQLSTATE)
DROP TRIGGER IF EXISTS trg_check_stock_before_order_item;

DELIMITER $$
CREATE TRIGGER trg_check_stock_before_order_item
BEFORE INSERT ON order_items
FOR EACH ROW
BEGIN
    DECLARE v_current_stock INT;

    SELECT stock INTO v_current_stock
    FROM products
    WHERE product_id = NEW.product_id;

    IF v_current_stock < NEW.quantity THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = '❌ កំហុស៖ ចំនួនស្តុកទំនិញមិនគ្រប់គ្រាន់សម្រាប់ការលក់នេះទេ!';
    END IF;
END$$
DELIMITER ;


-- ============================================================================
-- 📝 លំហាត់អនុវត្តន៍ (Exercises)
-- ============================================================================
-- លំហាត់ 1: បង្កើត Stored Function ឈ្មោះ `fn_customer_tier(p_spent DECIMAL(12,2))` ដែលទទួលយកចំនួនទឹកប្រាក់
--          រួចបញ្ចេញអក្សរ `VARCHAR(20)`:
--          - បើ >= 500 -> 'Gold'
--          - បើ >= 100 -> 'Silver'
--          - ក្រៅពីនេះ  -> 'Bronze'

-- លំហាត់ 2: បង្កើត Trigger `trg_employee_salary_audit` (`AFTER UPDATE ON employees`)
--          ដើម្បីកត់ត្រាចូលតារាង `audit_logs` នៅពេលប្រាក់ខែបុគ្គលិក (`salary`) ត្រូវបានផ្លាស់ប្ដូរ។


-- ============================================================================
-- ✅ ចម្លើយគំរូ (Solutions)
-- ============================================================================
/*
-- ចម្លើយលំហាត់ 1:
DROP FUNCTION IF EXISTS fn_customer_tier;
DELIMITER $$
CREATE FUNCTION fn_customer_tier(p_spent DECIMAL(12,2))
RETURNS VARCHAR(20)
DETERMINISTIC
BEGIN
    IF p_spent >= 500 THEN
        RETURN 'Gold';
    ELSEIF p_spent >= 100 THEN
        RETURN 'Silver';
    ELSE
        RETURN 'Bronze';
    END IF;
END$$
DELIMITER ;

SELECT fn_customer_tier(650.00) AS sample_tier;

-- ចម្លើយលំហាត់ 2:
DROP TRIGGER IF EXISTS trg_employee_salary_audit;
DELIMITER $$
CREATE TRIGGER trg_employee_salary_audit
AFTER UPDATE ON employees
FOR EACH ROW
BEGIN
    IF OLD.salary <> NEW.salary THEN
        INSERT INTO audit_logs (table_name, action, record_id, details)
        VALUES (
            'employees',
            'SALARY_UPDATE',
            NEW.emp_id,
            CONCAT(NEW.full_name, ': $', OLD.salary, ' -> $', NEW.salary)
        );
    END IF;
END$$
DELIMITER ;
*/
