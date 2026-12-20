# 🐍 Python + 🗄️ SQL — ផែនការសិក្សា ពីកម្រិតដំបូង ដល់កម្រិតខ្ពស់

> **គោលដៅ៖** ចេះសរសេរ Python និង SQL ដើម្បីវិភាគទិន្នន័យ (Data Analysis) និងឈានទៅ Data Engineering។
> **រយៈពេល៖** ប្រហែល **16 សប្តាហ៍** (1–2 ម៉ោង/ថ្ងៃ)
> **ទិន្នន័យអនុវត្ត៖** ប្រើឯកសារ CSV ក្នុង folder `data-analysis-practice/` របស់អ្នក
> (`raw_ecommerce_sales.csv`, `raw_food_delivery.csv`, `raw_hr_employees.csv`, `raw_telecom_churn.csv`)

---

## 🗺️ ផែនទីរួម (Roadmap)

| ដំណាក់កាល | សប្តាហ៍ | ប្រធានបទ | កម្រិត |
|---|---|---|---|
| 0 | មុនចាប់ផ្តើម | ដំឡើងឧបករណ៍ | 🟢 |
| 1 | 1–4 | Python មូលដ្ឋាន | 🟢 Beginner |
| 2 | 5–7 | SQL មូលដ្ឋាន | 🟢 Beginner |
| 3 | 8–10 | Python សម្រាប់ទិន្នន័យ (Pandas) | 🟡 Intermediate |
| 4 | 11–12 | SQL កម្រិតមធ្យម (JOIN, Subquery) | 🟡 Intermediate |
| 5 | 13 | ភ្ជាប់ Python + SQL ជាមួយគ្នា | 🟡 Intermediate |
| 6 | 14–15 | SQL & Python កម្រិតខ្ពស់ | 🔴 Advanced |
| 7 | 16 | គម្រោងចុងក្រោយ (Final Project) | 🔴 Advanced |

```mermaid
flowchart LR
    A["0. ដំឡើងឧបករណ៍"] --> B["1. Python មូលដ្ឋាន"]
    B --> C["2. SQL មូលដ្ឋាន"]
    C --> D["3. Pandas"]
    D --> E["4. SQL មធ្យម"]
    E --> F["5. Python + SQL"]
    F --> G["6. កម្រិតខ្ពស់"]
    G --> H["7. Final Project"]
```

---

## 🧰 ដំណាក់កាល 0 — ដំឡើងឧបករណ៍

| ឧបករណ៍ | ប្រើសម្រាប់ |
|---|---|
| **Python 3.12+** | ភាសាសរសេរកម្មវិធី |
| **VS Code** + Python extension | កន្លែងសរសេរកូដ |
| **Jupyter Notebook** (`pip install notebook`) | សាកកូដម្តងមួយផ្នែកៗ |
| **SQLite** (មានស្រាប់ក្នុង Python) | Database ងាយៗសម្រាប់រៀន |
| **PostgreSQL** + **DBeaver** | Database ពិតប្រាកដ (ដំណាក់កាល 4 ឡើងទៅ) |

```bash
python3 -m venv venv
source venv/bin/activate
pip install notebook pandas matplotlib sqlalchemy psycopg2-binary
```

---

# 🟢 ដំណាក់កាល 1 — Python មូលដ្ឋាន (សប្តាហ៍ 1–4)

### មេរៀន 1.1 — Variable និង Data Types
- `int`, `float`, `str`, `bool`
- `print()`, `input()`, `type()`
- ការបំលែងប្រភេទ (Type casting)

```python
name = "Kimheng"
age = 22
salary = 730.27
is_student = True
print(f"ឈ្មោះ {name} អាយុ {age} ឆ្នាំ")
```
📝 **លំហាត់៖** សរសេរកម្មវិធីសួរតម្លៃទំនិញ និងចំនួន រួចគណនាតម្លៃសរុប។

### មេរៀន 1.2 — Operators និង String
- `+ - * / // % **`, `== != > <`, `and or not`
- String methods: `.upper()`, `.lower()`, `.strip()`, `.replace()`, `.split()`

```python
price = "$115.13"
clean = float(price.replace("$", ""))   # 115.13
dept = "it ".strip().upper()            # "IT"
```
📝 **លំហាត់៖** សម្អាត `" Phnom Penh "` ឲ្យទៅជា `"phnom penh"`។

### មេរៀន 1.3 — លក្ខខណ្ឌ (if / elif / else)
```python
score = 4.9
if score >= 4.5:
    print("ពេញចិត្តខ្លាំង")
elif score >= 3:
    print("ធម្មតា")
else:
    print("មិនពេញចិត្ត")
```
📝 **លំហាត់៖** គណនានិទ្ទេស (A, B, C, D, F) ពីពិន្ទុ។

### មេរៀន 1.4 — Loop (for / while)
```python
for i in range(1, 6):
    print(i)

count = 0
while count < 3:
    count += 1
```
- `break`, `continue`, `range()`, `enumerate()`

📝 **លំហាត់៖** បង្ហាញតារាងគុណ 1 ដល់ 10។

### មេរៀន 1.5 — Data Structures
| ប្រភេទ | ឧទាហរណ៍ | លក្ខណៈ |
|---|---|---|
| `list` | `[1, 2, 3]` | មានលំដាប់ កែប្រែបាន |
| `tuple` | `(1, 2)` | កែប្រែមិនបាន |
| `set` | `{1, 2}` | គ្មានតម្លៃស្ទួន |
| `dict` | `{"city": "PP"}` | key → value |

```python
orders = [
    {"id": "ORD-1000", "city": "Phnom Penh", "qty": 2, "price": 115.13},
    {"id": "ORD-1001", "city": "Siem Reap", "qty": 1, "price": 40.00},
]
total = sum(o["qty"] * o["price"] for o in orders)
```
📝 **លំហាត់៖** រាប់ចំនួន order តាមទីក្រុងនីមួយៗ ដោយប្រើ `dict`។

### មេរៀន 1.6 — Function
```python
def clean_price(text: str) -> float:
    """លុប $ ហើយបំលែងទៅជាលេខ"""
    if not text:
        return 0.0
    return float(text.replace("$", "").strip())
```
- Parameters, default values, `return`, `*args`, `**kwargs`, `lambda`

### មេរៀន 1.7 — File I/O និង Error Handling
```python
import csv

with open("data-analysis-practice/raw_ecommerce_sales.csv") as f:
    reader = csv.DictReader(f)
    for row in reader:
        try:
            print(clean_price(row["unit_price"]))
        except ValueError:
            print("តម្លៃខុស:", row["unit_price"])
```

### មេរៀន 1.8 — Modules និង Packages
- `import math`, `from datetime import datetime`, `pip install`
- បង្កើត module ខ្លួនឯង (`utils.py`)

### 🎯 គម្រោងតូច ដំណាក់កាល 1
**"Mini Sales Report"** — អាន `raw_ecommerce_sales.csv` ដោយប្រើ `csv` module (មិនទាន់ប្រើ pandas) ហើយបង្ហាញ៖
1. ចំនួន order សរុប
2. ចំណូលសរុប (`quantity × unit_price`)
3. ទីក្រុងដែលមាន order ច្រើនជាងគេ

---

# 🟢 ដំណាក់កាល 2 — SQL មូលដ្ឋាន (សប្តាហ៍ 5–7)

> ចាប់ផ្តើមជាមួយ **SQLite** (គ្មានការដំឡើងច្រើន)។

### មេរៀន 2.1 — Database ជាអ្វី?
- Table, Row, Column, Primary Key
- ប្រភេទទិន្នន័យ៖ `INTEGER`, `REAL`, `TEXT`, `DATE`, `BOOLEAN`

### មេរៀន 2.2 — CREATE និង INSERT
```sql
CREATE TABLE employees (
    employee_id   TEXT PRIMARY KEY,
    department    TEXT NOT NULL,
    job_level     TEXT,
    hire_date     DATE,
    monthly_salary REAL
);

INSERT INTO employees VALUES ('EMP-3000', 'IT', 'Junior', '2024-01-20', 730.27);
```

### មេរៀន 2.3 — SELECT, WHERE, ORDER BY, LIMIT
```sql
SELECT employee_id, department, monthly_salary
FROM employees
WHERE monthly_salary > 1000
ORDER BY monthly_salary DESC
LIMIT 10;
```
- `AND`, `OR`, `IN`, `BETWEEN`, `LIKE`, `IS NULL`

### មេរៀន 2.4 — Aggregate Functions និង GROUP BY
```sql
SELECT department,
       COUNT(*)            AS total_emp,
       AVG(monthly_salary) AS avg_salary
FROM employees
GROUP BY department
HAVING COUNT(*) > 5;
```
> 💡 `WHERE` ច្រោះ **មុន** group, `HAVING` ច្រោះ **ក្រោយ** group។

### មេរៀន 2.5 — UPDATE, DELETE, ALTER
```sql
UPDATE employees SET department = 'IT' WHERE department = 'it ';
DELETE FROM employees WHERE monthly_salary IS NULL;
ALTER TABLE employees ADD COLUMN email TEXT;
```

### មេរៀន 2.6 — CASE WHEN និង Functions
```sql
SELECT employee_id,
       CASE
         WHEN monthly_salary >= 1500 THEN 'High'
         WHEN monthly_salary >= 800  THEN 'Medium'
         ELSE 'Low'
       END AS salary_band,
       UPPER(TRIM(department)) AS dept_clean
FROM employees;
```
- String: `UPPER`, `LOWER`, `TRIM`, `SUBSTR`, `REPLACE`
- Date: `DATE()`, `STRFTIME()` (SQLite) / `EXTRACT()` (PostgreSQL)
- `COALESCE`, `ROUND`, `CAST`

### 🎯 គម្រោងតូច ដំណាក់កាល 2
Import `raw_hr_employees.csv` ទៅក្នុង SQLite (ប្រើ DB Browser for SQLite ឬ `.import`) ហើយឆ្លើយ៖
1. Department ណាមានបុគ្គលិកច្រើនជាងគេ?
2. ប្រាក់ខែមធ្យមតាម `job_level`?
3. អត្រាឈប់ការងារ (`attrition = 'Yes'`) តាម department?

---

# 🟡 ដំណាក់កាល 3 — Python សម្រាប់ទិន្នន័យ (សប្តាហ៍ 8–10)

### មេរៀន 3.1 — Pandas មូលដ្ឋាន
```python
import pandas as pd

df = pd.read_csv("data-analysis-practice/raw_ecommerce_sales.csv")
df.head()
df.info()
df.describe()
df.shape
```

### មេរៀន 3.2 — ជ្រើសរើស និងច្រោះទិន្នន័យ
```python
df[["city", "category"]]
df[df["city"] == "Phnom Penh"]
df.loc[df["quantity"] > 2, ["order_id", "quantity"]]
```

### មេរៀន 3.3 — Data Cleaning 🧹 (សំខាន់បំផុត!)
```python
df["unit_price"]   = df["unit_price"].str.replace("$", "", regex=False).astype(float)
df["order_date"]   = pd.to_datetime(df["order_date"], format="%d-%m-%Y", errors="coerce")
df["discount_pct"] = df["discount_pct"].fillna(0)
df["city"]         = df["city"].str.strip().str.title()
df = df.drop_duplicates()
```
- `isna()`, `fillna()`, `dropna()`, `astype()`, `rename()`, `str.*`

### មេរៀន 3.4 — GroupBy, Merge, Pivot
```python
df["revenue"] = df["quantity"] * df["unit_price"] * (1 - df["discount_pct"] / 100)

df.groupby("city")["revenue"].sum().sort_values(ascending=False)
df.pivot_table(index="city", columns="category", values="revenue", aggfunc="sum")
```
> 💡 `groupby` ក្នុង Pandas = `GROUP BY` ក្នុង SQL, `merge` = `JOIN`

### មេរៀន 3.5 — Visualization
```python
import matplotlib.pyplot as plt

df.groupby("category")["revenue"].sum().plot(kind="bar")
plt.title("ចំណូលតាមប្រភេទទំនិញ")
plt.show()
```

### 🎯 គម្រោង ដំណាក់កាល 3
**Food Delivery Analysis** (`raw_food_delivery.csv`)
1. សម្អាត `order_amount_usd`
2. គណនា `delivery_minutes = delivered_time - order_time`
3. តើ `weather` និង `traffic_level` ប៉ះពាល់ដល់រយៈពេលដឹកជញ្ជូនយ៉ាងណា?
4. គូរ chart 3 យ៉ាង

---

# 🟡 ដំណាក់កាល 4 — SQL កម្រិតមធ្យម (សប្តាហ៍ 11–12)

> ប្តូរទៅប្រើ **PostgreSQL** ចាប់ពីពេលនេះ។

### មេរៀន 4.1 — Database Design និង Normalization
- Primary Key / Foreign Key
- 1NF, 2NF, 3NF
- ERD (Entity Relationship Diagram)

```mermaid
erDiagram
    CUSTOMERS ||--o{ ORDERS : places
    ORDERS ||--|{ ORDER_ITEMS : contains
    PRODUCTS ||--o{ ORDER_ITEMS : "appears in"
```

### មេរៀន 4.2 — JOIN
| JOIN | លទ្ធផល |
|---|---|
| `INNER JOIN` | តែជួរដែលត្រូវគ្នាទាំងសងខាង |
| `LEFT JOIN` | ទាំងអស់ពីខាងឆ្វេង + ត្រូវគ្នាពីខាងស្តាំ |
| `RIGHT JOIN` | ផ្ទុយពី LEFT |
| `FULL OUTER JOIN` | ទាំងអស់ពីសងខាង |
| `SELF JOIN` | Table join ជាមួយខ្លួនឯង |

```sql
SELECT c.customer_name, o.order_id, o.order_date
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id;
```

### មេរៀន 4.3 — Subquery
```sql
SELECT employee_id, monthly_salary
FROM employees
WHERE monthly_salary > (SELECT AVG(monthly_salary) FROM employees);
```
- Subquery ក្នុង `WHERE`, `FROM`, `SELECT`
- `EXISTS`, `NOT EXISTS`, `IN`

### មេរៀន 4.4 — UNION, INTERSECT, EXCEPT
```sql
SELECT city FROM customers
UNION
SELECT city FROM stores;
```

### មេរៀន 4.5 — Views និង Constraints
```sql
CREATE VIEW high_earners AS
SELECT * FROM employees WHERE monthly_salary > 1500;
```
- `UNIQUE`, `CHECK`, `DEFAULT`, `FOREIGN KEY ... ON DELETE CASCADE`

### 🎯 គម្រោង ដំណាក់កាល 4
រចនា database សម្រាប់ e-commerce (customers, products, orders, order_items) → បំបែក `raw_ecommerce_sales.csv` ទៅជា table ដែល normalize រួច → សរសេរ query 10 ដែលប្រើ JOIN និង Subquery។

---

# 🟡 ដំណាក់កាល 5 — ភ្ជាប់ Python + SQL (សប្តាហ៍ 13)

### មេរៀន 5.1 — `sqlite3`
```python
import sqlite3

conn = sqlite3.connect("practice.db")
cur = conn.cursor()
cur.execute("SELECT department, COUNT(*) FROM employees GROUP BY department")
print(cur.fetchall())
conn.close()
```
> ⚠️ **SQL Injection** — ប្រើ parameter ជានិច្ច៖
> `cur.execute("SELECT * FROM employees WHERE department = ?", (dept,))`
> ❌ កុំប្រើ f-string ក្នុង SQL!

### មេរៀន 5.2 — Pandas ↔ SQL
```python
import pandas as pd
from sqlalchemy import create_engine

engine = create_engine("postgresql://user:password@localhost:5432/course")

df = pd.read_csv("data-analysis-practice/raw_telecom_churn.csv")
df.to_sql("telecom_churn", engine, if_exists="replace", index=False)   # Python → SQL

result = pd.read_sql("""
    SELECT contract_type, AVG(monthly_charges) AS avg_charge
    FROM telecom_churn
    GROUP BY contract_type
""", engine)                                                            # SQL → Python
```

### មេរៀន 5.3 — Environment Variables
```python
import os
from dotenv import load_dotenv
load_dotenv()
DB_URL = os.getenv("DATABASE_URL")   # កុំដាក់ password ក្នុងកូដ!
```

### 🎯 គម្រោង ដំណាក់កាល 5 — Mini ETL
**E**xtract (អាន CSV ទាំង 4) → **T**ransform (សម្អាតដោយ Pandas) → **L**oad (ដាក់ចូល PostgreSQL)

---

# 🔴 ដំណាក់កាល 6 — កម្រិតខ្ពស់ (សប្តាហ៍ 14–15)

## 🗄️ SQL កម្រិតខ្ពស់

### មេរៀន 6.1 — CTE (Common Table Expression)
```sql
WITH dept_avg AS (
    SELECT department, AVG(monthly_salary) AS avg_sal
    FROM employees
    GROUP BY department
)
SELECT e.employee_id, e.department, e.monthly_salary, d.avg_sal
FROM employees e
JOIN dept_avg d USING (department)
WHERE e.monthly_salary > d.avg_sal;
```
- Recursive CTE (ឧ. រចនាសម្ព័ន្ធអ្នកគ្រប់គ្រង → បុគ្គលិក)

### មេរៀន 6.2 — Window Functions ⭐
```sql
SELECT employee_id, department, monthly_salary,
       RANK()       OVER (PARTITION BY department ORDER BY monthly_salary DESC) AS rank_in_dept,
       AVG(monthly_salary) OVER (PARTITION BY department)                       AS dept_avg,
       SUM(monthly_salary) OVER (ORDER BY hire_date)                             AS running_total,
       LAG(monthly_salary) OVER (ORDER BY hire_date)                             AS prev_salary
FROM employees;
```
- `ROW_NUMBER`, `RANK`, `DENSE_RANK`, `NTILE`, `LAG`, `LEAD`, `FIRST_VALUE`
- Moving average: `ROWS BETWEEN 6 PRECEDING AND CURRENT ROW`

### មេរៀន 6.3 — Performance
- **Index**: `CREATE INDEX idx_dept ON employees(department);`
- `EXPLAIN ANALYZE` — អានផែនការ query
- ជៀសវាង `SELECT *`, ប្រើ index លើ column ក្នុង `WHERE`/`JOIN`

### មេរៀន 6.4 — Transactions និង Stored Procedures
```sql
BEGIN;
UPDATE accounts SET balance = balance - 100 WHERE id = 1;
UPDATE accounts SET balance = balance + 100 WHERE id = 2;
COMMIT;   -- ឬ ROLLBACK;
```
- ACID, Functions, Triggers

## 🐍 Python កម្រិតខ្ពស់

### មេរៀន 6.5 — OOP (Object-Oriented Programming)
```python
class DataCleaner:
    def __init__(self, df):
        self.df = df

    def strip_text(self, cols):
        for c in cols:
            self.df[c] = self.df[c].str.strip()
        return self

    def to_money(self, col):
        self.df[col] = self.df[col].str.replace("$", "", regex=False).astype(float)
        return self

clean_df = DataCleaner(df).strip_text(["city"]).to_money("unit_price").df
```
- Class, Object, Inheritance, Encapsulation, `@property`, `@staticmethod`

### មេរៀន 6.6 — Python កម្រិតខ្ពស់ផ្សេងៗ
- List / Dict comprehension
- Generators (`yield`) — អានឯកសារធំៗ
- Decorators
- Type hints និង `dataclasses`
- `logging` ជំនួស `print`
- Unit test ជាមួយ `pytest`

### មេរៀន 6.7 — ឧបករណ៍ Data Engineering (ណែនាំ)
- **Git & GitHub** — គ្រប់គ្រងកូដ
- **Docker** — រត់ PostgreSQL ងាយៗ
- **Apache Airflow** — កំណត់ពេល ETL pipeline
- **dbt** — SQL transformation
- **Polars / DuckDB** — ទិន្នន័យធំ លឿនជាង Pandas

---

# 🔴 ដំណាក់កាល 7 — គម្រោងចុងក្រោយ (សប្តាហ៍ 16)

### 🏆 "Cambodia Business Analytics Pipeline"

```mermaid
flowchart LR
    A["CSV ទាំង 4"] --> B["Python: Extract"]
    B --> C["Pandas: Clean & Transform"]
    C --> D["PostgreSQL: Load"]
    D --> E["SQL: CTE + Window Functions"]
    E --> F["Report / Dashboard"]
```

**តម្រូវការ៖**
1. ✅ Python ETL script (ប្រើ OOP + logging + error handling)
2. ✅ Database ដែល normalize (មាន PK/FK/Index)
3. ✅ SQL query យ៉ាងតិច 15 (មាន JOIN, CTE, Window Function)
4. ✅ Chart ឬ Dashboard (Matplotlib / Streamlit / Power BI)
5. ✅ ដាក់លើ GitHub ជាមួយ `README.md`

**សំណួរអាជីវកម្មគំរូ៖**
- 📦 E-commerce: ចំណូលប្រចាំខែ និងកំណើន month-over-month តាមទីក្រុង
- 🛵 Food Delivery: តំបន់ (`district`) ណាដឹកយឺតជាងគេពេលភ្លៀង?
- 👔 HR: តើ overtime ទាក់ទងនឹងការឈប់ការងារ (attrition) ដែរឬទេ?
- 📱 Telecom: អតិថិជនប្រភេទណាងាយ churn ជាងគេ?

---

## ✅ Checklist វាយតម្លៃខ្លួនឯង

**🟢 Beginner**
- [ ] សរសេរ function, loop, if បាន
- [ ] ប្រើ list និង dict បានស្ទាត់
- [ ] សរសេរ `SELECT ... WHERE ... GROUP BY ... HAVING` បាន

**🟡 Intermediate**
- [ ] សម្អាតទិន្នន័យ "កខ្វក់" ដោយ Pandas បាន
- [ ] ប្រើ JOIN គ្រប់ប្រភេទ និង Subquery បាន
- [ ] ភ្ជាប់ Python ទៅ PostgreSQL និងការពារ SQL Injection បាន

**🔴 Advanced**
- [ ] សរសេរ CTE និង Window Functions បាន
- [ ] ប្រើ Index និងអាន `EXPLAIN ANALYZE` បាន
- [ ] សរសេរ ETL pipeline ដោយ OOP + test បាន

---

## 📚 ធនធានឥតគិតថ្លៃ

| ប្រធានបទ | ធនធាន |
|---|---|
| Python | [Python Official Tutorial](https://docs.python.org/3/tutorial/), [W3Schools Python](https://www.w3schools.com/python/) |
| Pandas | [Pandas Getting Started](https://pandas.pydata.org/docs/getting_started/) , Kaggle Learn (Pandas) |
| SQL | [SQLBolt](https://sqlbolt.com/), [Mode SQL Tutorial](https://mode.com/sql-tutorial/) |
| SQL អនុវត្ត | [LeetCode SQL 50](https://leetcode.com/studyplan/top-sql-50/), [HackerRank SQL](https://www.hackerrank.com/domains/sql) |
| PostgreSQL | [PostgreSQL Tutorial](https://www.postgresqltutorial.com/) |

> 💡 **គន្លឹះ៖** រៀន 30% អាន + 70% សរសេរកូដ។ រាល់មេរៀន ត្រូវសាកកូដដោយខ្លួនឯង កុំត្រឹម copy!
