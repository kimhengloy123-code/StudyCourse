# 🐬 មេរៀន MySQL ពេញលេញ — ពីកម្រិតដំបូង ដល់កម្រិតខ្ពស់ (Beginner → Advanced)

> **គោលដៅ៖** ចេះប្រើប្រាស់ **MySQL 8.x** យ៉ាងស្ទាត់ជំនាញ សម្រាប់ធ្វើជា Backend Developer, Data Analyst, ឬ Data Engineer។
> **ភាសាពន្យល់៖** ភាសាខ្មែរ (រួមជាមួយពាក្យបច្ចេកទេស SQL ជាភាសាអង់គ្លេស ដើម្បីងាយស្រួលយកទៅធ្វើការផ្ទាល់)។
> **ទិន្នន័យអនុវត្តផ្ទាល់៖** Database គំរូ `cambodia_shop` (ហាងលក់ទំនិញនៅកម្ពុជា) ដែលគាំទ្រអក្សរខ្មែរ (`utf8mb4`) ពេញលេញ។

---

## 🗺️ ផែនទីមេរៀនទាំង ១២ (Learning Roadmap)

```mermaid
flowchart TD
    S["00. រៀបចំ Database គំរូ (cambodia_shop)"] --> B1["🟢 កម្រិតដំបូង (Beginner)<br/>មេរៀនទី 01 – 04"]
    B1 --> I1["🟡 កម្រិតមធ្យម (Intermediate)<br/>មេរៀនទី 05 – 08"]
    I1 --> A1["🔴 កម្រិតខ្ពស់ (Advanced)<br/>មេរៀនទី 09 – 12"]
```

| ល.រ | ឯកសារមេរៀន | ប្រធានបទសំខាន់ៗ | កម្រិត |
|---|---|---|---|
| **00** | `00_setup_database.sql` | បង្កើត Database `cambodia_shop` និងបញ្ចូលទិន្នន័យគំរូ | ⚙️ Setup |
| **01** | `01_ddl_and_datatypes.sql` | `CREATE/ALTER/DROP`, ប្រភេទទិន្នន័យ MySQL (`INT`, `DECIMAL`, `VARCHAR`, `ENUM`, `DATE`, `JSON`), Constraints | 🟢 Beginner |
| **02** | `02_crud_operations.sql` | `INSERT`, `ON DUPLICATE KEY UPDATE`, `SELECT`, `UPDATE`, `DELETE` | 🟢 Beginner |
| **03** | `03_filtering_sorting.sql` | `WHERE`, `AND/OR`, `IN`, `BETWEEN`, `LIKE`, `REGEXP`, `IS NULL`, `ORDER BY`, `LIMIT` | 🟢 Beginner |
| **04** | `04_builtin_functions.sql` | String, Math, Date/Time (`DATEDIFF`, `DATE_FORMAT`) និង Conditional (`IF`, `COALESCE`, `CASE`) | 🟢 Beginner |
| **05** | `05_aggregation_groupby.sql` | `COUNT`, `SUM`, `AVG`, `MIN`, `MAX`, `GROUP_CONCAT`, `GROUP BY`, `HAVING`, `WITH ROLLUP` | 🟡 Intermediate |
| **06** | `06_joins_and_unions.sql` | `INNER JOIN`, `LEFT/RIGHT JOIN`, Self-Join, `CROSS JOIN`, `FULL JOIN` (តាម `UNION`) | 🟡 Intermediate |
| **07** | `07_subqueries_and_cte.sql` | Subqueries (`IN`, `EXISTS`), Derived Tables, `WITH` (CTE) និង `WITH RECURSIVE` | 🟡 Intermediate |
| **08** | `08_views_and_indexes.sql` | `CREATE VIEW`, `CREATE INDEX` (Composite, Full-Text), វិភាគល្បឿនជាមួយ `EXPLAIN` | 🟡 Intermediate |
| **09** | `09_window_functions.sql` | `OVER(PARTITION BY...)`, `ROW_NUMBER`, `RANK`, `DENSE_RANK`, `LAG/LEAD`, Running Total | 🔴 Advanced |
| **10** | `10_stored_procedures_triggers.sql` | `PROCEDURE`, `FUNCTION`, `TRIGGER` (កាត់ស្តុក & Audit Log ស្វ័យប្រវត្តិ), `EVENT` | 🔴 Advanced |
| **11** | `11_transactions_locking_json.sql` | ACID, `START TRANSACTION`, `COMMIT/ROLLBACK`, `FOR UPDATE`, និងការទាញទិន្នន័យ `JSON` | 🔴 Advanced |
| **12** | `12_security_backup_optimization.sql` | `CREATE USER`, `GRANT/REVOKE`, `mysqldump`, តិចនិកធ្វើឲ្យ Query លឿន + **លំហាត់បញ្ចប់វគ្គ** | 🔴 Advanced |

---

## 🧰 របៀបចាប់ផ្ដើមប្រើប្រាស់ (នៅលើ Linux / Ubuntu របស់អ្នក)

ម៉ាស៊ីនរបស់អ្នកមានដំឡើង **MySQL 8.4** រួចជាស្រេច! ខាងក្រោមជាវិធីចាប់ផ្ដើម៖

### ១. ពិនិត្យ និងបើកដំណើរការ MySQL Server
```bash
sudo systemctl status mysql
# បើវាមិនទាន់ដើរ សូមបើកវា៖
sudo systemctl start mysql
```

### ២. បង្កើត Database គំរូ `cambodia_shop`
```bash
cd "/home/norn-kimheng/Downloads/Free Course/mysql-course"
sudo mysql < 00_setup_database.sql
```
*(បើអ្នកមានបង្កើត User ផ្ទាល់ខ្លួន អាចប្រើ `mysql -u your_user -p < 00_setup_database.sql`)*

### ៣. បង្កើត User ផ្ទាល់ខ្លួនសម្រាប់ភ្ជាប់តាម DBeaver / VS Code / Terminal (ណែនាំ!)
នៅលើ Ubuntu គណនី `root` របស់ MySQL ប្រើ `sudo` ជាលំនាំដើម។ ដើម្បីងាយស្រួលភ្ជាប់ពីកម្មវិធី GUI (ដូចជា **DBeaver**, **MySQL Workbench**, ឬ **VS Code**) អ្នកអាចបង្កើត User ផ្ទាល់ខ្លួនម្ដងគត់ដោយរត់ពាក្យបញ្ជានេះក្នុង Terminal៖
```bash
sudo mysql -e "CREATE USER IF NOT EXISTS 'kimheng'@'localhost' IDENTIFIED BY 'mysql123'; GRANT ALL PRIVILEGES ON cambodia_shop.* TO 'kimheng'@'localhost'; FLUSH PRIVILEGES;"
```
បន្ទាប់មក អ្នកអាចចូលប្រើដោយមិនបាច់ `sudo`៖
```bash
mysql -u kimheng -pmysql123 cambodia_shop
```
ឬភ្ជាប់ក្នុង **DBeaver / VS Code** ដោយប្រើ៖
- **Host:** `localhost` | **Port:** `3306`
- **Database:** `cambodia_shop`
- **Username:** `kimheng` | **Password:** `mysql123`

---

## 🏗️ រចនាសម្ព័ន្ធតារាងក្នុង `cambodia_shop` (ER Diagram)

```mermaid
erDiagram
    departments ||--o{ employees : "មានបុគ្គលិក"
    employees ||--o{ employees : "គ្រប់គ្រង (manager_id)"
    customers ||--o{ orders : "បញ្ជាទិញ"
    employees ||--o{ orders : "លក់ដោយ"
    orders ||--|{ order_items : "រួមមានទំនិញ"
    products ||--o{ order_items : "ស្ថិតក្នុងវិក្កយបត្រ"

    departments {
        INT dept_id PK
        VARCHAR dept_name
        VARCHAR location
    }
    employees {
        INT emp_id PK
        VARCHAR full_name
        ENUM gender
        INT dept_id FK
        INT manager_id FK
        DATE hire_date
        DECIMAL salary
    }
    customers {
        INT customer_id PK
        VARCHAR full_name
        VARCHAR city
        VARCHAR phone
        JSON preferences
    }
    products {
        INT product_id PK
        VARCHAR product_name
        VARCHAR category
        DECIMAL cost_price
        DECIMAL unit_price
        INT stock
    }
    orders {
        INT order_id PK
        INT customer_id FK
        INT emp_id FK
        DATETIME order_date
        ENUM status
        ENUM payment_method
    }
    order_items {
        INT order_item_id PK
        INT order_id FK
        INT product_id FK
        INT quantity
        DECIMAL unit_price
        DECIMAL discount
    }
```

---

## 💡 លំដាប់នៃការដំណើរការរបស់ SQL (SQL Execution Order)

សិស្សភាគច្រើនច្រឡំថា MySQL អានកូដពីលើចុះក្រោមតាមអ្វីដែលយើងសរសេរ ប៉ុន្តែតាមពិត **MySQL ដំណើរការតាមលំដាប់ខាងក្រោម**៖

| លំដាប់យើងសរសេរ (Syntax Order) | លំដាប់ MySQL ដំណើរការពិត (Execution Order) | តួនាទី |
|---|---|---|
| `1. SELECT` | **1. `FROM` & `JOIN`** | ប្រមូល និងភ្ជាប់តារាងទិន្នន័យជាមុន |
| `2. FROM / JOIN` | **2. `WHERE`** | ចម្រាញ់យកតែជួរដេក (rows) ដែលត្រូវលក្ខខណ្ឌ |
| `3. WHERE` | **3. `GROUP BY`** | ផ្ដុំទិន្នន័យជាក្រុមៗ |
| `4. GROUP BY` | **4. `HAVING`** | ចម្រាញ់ក្រុមទិន្នន័យក្រោយពេលផ្ដុំរួច |
| `5. HAVING` | **5. `SELECT`** | គណនា និងជ្រើសរើសជួរឈរ (columns) + Window Functions |
| `6. ORDER BY` | **6. `DISTINCT`** | លុបជួរទិន្នន័យស្ទួន |
| `7. LIMIT` | **7. `ORDER BY`** | តម្រៀបលទ្ធផល (តូចទៅធំ ឬ ធំទៅតូច) |
| | **8. `LIMIT / OFFSET`** | កាត់យកតែចំនួនជួរដែលចង់បង្ហាញ |

> **គន្លឹះសំខាន់៖** ដោយសារ `WHERE` ដើរមុន `SELECT` ទើបយើង **មិនអាច** យកឈ្មោះ Alias (ឧ. `AS total_amount`) ទៅដាក់ក្នុង `WHERE` បានទេ! ប៉ុន្តែក្នុង MySQL យើងអាចយក Alias ទៅប្រើក្នុង `GROUP BY`, `HAVING`, និង `ORDER BY` បាន។

---

## 🎯 គន្លឹះរៀនឲ្យឆាប់ចេះ
1. **កុំគ្រាន់តែអានភ្នែកទទេ៖** បើកឯកសារ `.sql` នីមួយៗ រួចសាកកែលេខ កែលក្ខខណ្ឌ ហើយ Run មើលលទ្ធផល។
2. **ធ្វើលំហាត់នៅចុងមេរៀន៖** នៅចុងឯកសារ `.sql` នីមួយៗ សុទ្ធតែមាន **📝 លំហាត់អនុវត្តន៍** និង **✅ ចម្លើយគំរូ** នៅខាងក្រោមបង្អស់។ សាកសរសេរដោយខ្លួនឯងសិន មុននឹងអូសចុះទៅមើលចម្លើយ!
3. **បើធ្វើខុស ឬលុបទិន្នន័យជ្រុល៖** កុំបារម្ភ! គ្រាន់តែរត់ `00_setup_database.sql` ម្ដងទៀត ទិន្នន័យទាំងអស់នឹងត្រឡប់មកដូចដើមវិញភ្លាម។
