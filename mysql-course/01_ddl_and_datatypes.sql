-- ============================================================================
-- មេរៀនទី 01: DDL & ប្រភេទទិន្នន័យក្នុង MySQL (DDL & Data Types) — 🟢 Beginner
-- ============================================================================
-- DDL (Data Definition Language) គឺជាក្រុមពាក្យបញ្ជាសម្រាប់បង្កើត កែប្រែ និងលុប
-- រចនាសម្ព័ន្ធ Database ឬ Table (ដូចជា CREATE, ALTER, DROP, TRUNCATE)។
-- ============================================================================

USE cambodia_shop;

-- ============================================================================
-- ផ្នែកទី 1: ពិនិត្យមើល Database និង Table ដែលមានស្រាប់
-- ============================================================================
SHOW DATABASES;              -- បង្ហាញ Database ទាំងអស់ក្នុង MySQL Server
SHOW TABLES;                 -- បង្ហាញតារាងទាំងអស់ក្នុង cambodia_shop
DESCRIBE products;           -- មើលរចនាសម្ព័ន្ធជួរឈរ (Columns) នៃតារាង products
SHOW CREATE TABLE products;  -- មើលកូដ SQL ពេញលេញដែលបានបង្កើតតារាង products

-- ============================================================================
-- ផ្នែកទី 2: ប្រភេទទិន្នន័យសំខាន់ៗក្នុង MySQL (Common MySQL Data Types)
-- ============================================================================
/*
 1. លេខ (Numeric Types):
    - TINYINT        : លេខតូច (-128 ដល់ 127) ឬ BOOLEAN (0 = FALSE, 1 = TRUE)
    - INT            : លេខគត់ធម្មតា (ប្រើញឹកញាប់បំផុតសម្រាប់ ID, ចំនួនស្តុក)
    - BIGINT         : លេខគត់ធំខ្លាំង (សម្រាប់ប្រព័ន្ធមានទិន្នន័យរាប់ពាន់លានជួរ)
    - DECIMAL(M, D)  : លេខទសភាគជាក់លាក់ 100% (ឧ. DECIMAL(10,2) សម្រាប់លុយ/តម្លៃ!)
                       ⚠️ កុំប្រើ FLOAT/DOUBLE សម្រាប់គណនាលុយ ព្រោះវាអាចល្អៀងក្បៀស!

 2. អក្សរ (String Types):
    - CHAR(N)        : អក្សរប្រវែងថេរ (ឧ. CHAR(2) សម្រាប់កូដប្រទេស 'KH', 'US')
    - VARCHAR(N)     : អក្សរប្រវែងប្រែប្រួល (ឧ. VARCHAR(150) សម្រាប់ឈ្មោះ អ៊ីមែល)
    - TEXT           : អត្ថបទវែងៗ (ដូចជាការពិពណ៌នាទំនិញ ឬអត្ថបទព័ត៌មាន)
    - ENUM('A','B')  : កំណត់ឲ្យជ្រើសរើសតែតម្លៃណាមួយក្នុងបញ្ជីប៉ុណ្ណោះ

 3. កាលបរិច្ឆេទ និងម៉ោង (Date & Time Types):
    - DATE           : ថ្ងៃខែឆ្នាំ 'YYYY-MM-DD' (ឧ. '2025-04-18')
    - DATETIME       : ថ្ងៃខែឆ្នាំ + ម៉ោង 'YYYY-MM-DD HH:MM:SS'
    - TIMESTAMP      : ស្រដៀង DATETIME តែបម្លែងតាម Timezone ស្វ័យប្រវត្តិ

 4. ទិន្នន័យទំនើប:
    - JSON           : រក្សាទុកទិន្នន័យទម្រង់ JSON និងអាច Query ចូលក្នុង Key បាន
*/

-- ============================================================================
-- ផ្នែកទី 3: ការបង្កើតតារាងថ្មី និង Constraints (CREATE TABLE)
-- ============================================================================
-- Constraints គឺជា "ច្បាប់ការពារទិន្នន័យ" កុំឲ្យបញ្ចូលទិន្នន័យខុស៖
--   • PRIMARY KEY    : អត្តសញ្ញាណសម្គាល់ជួរនីមួយៗ (មិនស្ទួន និងមិនទទេ)
--   • AUTO_INCREMENT : កើនលេខស្វ័យប្រវត្តិ (1, 2, 3...)
--   • NOT NULL       : ហាមទុកទទេ
--   • UNIQUE         : ហាមមានតម្លៃស្ទួនគ្នា
--   • DEFAULT        : តម្លៃដើមប្រសិនបើគេមិនបានបញ្ចូល
--   • CHECK          : ត្រួតពិនិត្យលក្ខខណ្ឌ (MySQL 8.0.16+ គាំទ្រពេញលេញ)
--   • FOREIGN KEY    : ភ្ជាប់ទំនាក់ទំនងទៅតារាងមួយទៀត

DROP TABLE IF EXISTS suppliers;

CREATE TABLE suppliers (
    supplier_id   INT AUTO_INCREMENT PRIMARY KEY,
    company_name  VARCHAR(150) NOT NULL,
    contact_phone VARCHAR(20)  NOT NULL UNIQUE,
    country       VARCHAR(60)  NOT NULL DEFAULT 'Cambodia',
    rating        DECIMAL(2,1) DEFAULT 5.0 CHECK (rating BETWEEN 1.0 AND 5.0),
    created_at    DATETIME     DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- ============================================================================
-- ផ្នែកទី 4: ការកែប្រែរចនាសម្ព័ន្ធតារាង (ALTER TABLE)
-- ============================================================================

-- 4.1 បន្ថែមជួរឈរថ្មី (ADD COLUMN)
ALTER TABLE suppliers
    ADD COLUMN email VARCHAR(120) UNIQUE AFTER contact_phone;

-- 4.2 កែប្រែប្រភេទទិន្នន័យ (MODIFY COLUMN)
ALTER TABLE suppliers
    MODIFY COLUMN company_name VARCHAR(200) NOT NULL;

-- 4.3 ប្ដូរឈ្មោះជួរឈរ (RENAME COLUMN - MySQL 8.0+)
ALTER TABLE suppliers
    RENAME COLUMN contact_phone TO phone_number;

DESCRIBE suppliers;

-- ============================================================================
-- ផ្នែកទី 5: TRUNCATE vs DROP (ប្រយ័ត្នពេលប្រើ!)
-- ============================================================================
-- • TRUNCATE TABLE suppliers; -> លុបទិន្នន័យទាំងអស់ចេញពីតារាង និង Reset AUTO_INCREMENT មក 1 វិញ (តារាងនៅដដែល)
-- • DROP TABLE suppliers;     -> លុបទាំងទិន្នន័យ លុបទាំងតារាងចោលទាំងស្រុង!

DROP TABLE IF EXISTS suppliers;


-- ============================================================================
-- 📝 លំហាត់អនុវត្តន៍ (Exercises)
-- ============================================================================
-- លំហាត់ 1: បង្កើតតារាងឈ្មោះ `coupons` សម្រាប់បញ្ចុះតម្លៃ ដែលមានជួរឈរ៖
--   - coupon_id       : លេខកើនស្វ័យប្រវត្តិ និងជា Primary Key
--   - code            : អក្សរប្រវែងអតិបរមា 30 តួ ហាមទទេ និងហាមស្ទួន
--   - discount_pct    : លេខទសភាគ DECIMAL(5,2) ហាមទទេ និងត្រូវនៅចន្លោះ > 0 និង <= 100
--   - expired_date    : កាលបរិច្ឆេទ (DATE) ហាមទទេ
--   - is_active       : BOOLEAN មានតម្លៃដើម TRUE

-- លំហាត់ 2: ប្រើ ALTER TABLE បន្ថែមជួរឈរ `max_uses` (ប្រភេទ INT មានតម្លៃដើម 100) ទៅក្នុងតារាង `coupons`។

-- លំហាត់ 3: ពិនិត្យរចនាសម្ព័ន្ធតារាង `coupons` ដោយប្រើ DESCRIBE រួចលុបតារាង `coupons` ចោលវិញដើម្បីរក្សា Database ឲ្យស្អាត។


-- ============================================================================
-- ✅ ចម្លើយគំរូ (Solutions) — សាកសរសេរខ្លួនឯងសិនមុនមើល!
-- ============================================================================
/*
-- ចម្លើយលំហាត់ 1:
CREATE TABLE coupons (
    coupon_id    INT AUTO_INCREMENT PRIMARY KEY,
    code         VARCHAR(30)  NOT NULL UNIQUE,
    discount_pct DECIMAL(5,2) NOT NULL CHECK (discount_pct > 0 AND discount_pct <= 100),
    expired_date DATE         NOT NULL,
    is_active    BOOLEAN      DEFAULT TRUE
) ENGINE=InnoDB;

-- ចម្លើយលំហាត់ 2:
ALTER TABLE coupons
    ADD COLUMN max_uses INT DEFAULT 100;

-- ចម្លើយលំហាត់ 3:
DESCRIBE coupons;
DROP TABLE IF EXISTS coupons;
*/
