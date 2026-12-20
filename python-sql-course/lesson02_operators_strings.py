# មេរៀនទី 2 — Operators និង String
# រត់ឯកសារនេះ: python3 python-sql-course/lesson02_operators_strings.py

# ---------- 1) Math Operators ----------
a = 17
b = 5
print("a + b  =", a + b)    # 22  បូក
print("a - b  =", a - b)    # 12  ដក
print("a * b  =", a * b)    # 85  គុណ
print("a / b  =", a / b)    # 3.4 ចែក (ទទួលបាន float ជានិច្ច)
print("a // b =", a // b)   # 3   ចែកយកចំនួនគត់
print("a % b  =", a % b)    # 2   សំណល់
print("a ** 2 =", a ** 2)   # 289 ស្វ័យគុណ

# ---------- 2) Comparison (ផ្តល់លទ្ធផល True/False) ----------
print(a > b)     # True
print(a == 17)   # True   (== សួរថា "ស្មើទេ?")
print(a != 17)   # False  (!= មានន័យថា "មិនស្មើ")

# ---------- 3) Logical: and / or / not ----------
age = 22
has_id = True
print(age >= 18 and has_id)   # True ទាំងពីរ → True
print(age < 18 or has_id)     # មួយណា True ក៏ True
print(not has_id)             # False

# ---------- 4) String methods ----------
city = "  phnom PENH  "
print(city.strip())           # "phnom PENH"  លុប space ខាងមុខ/ក្រោយ
print(city.strip().title())   # "Phnom Penh"
print(city.upper())           # "  PHNOM PENH  "
print(city.lower())           # "  phnom penh  "

price_text = "$115.13"
price = float(price_text.replace("$", ""))   # លុប $ រួចបំលែងទៅ float
print(price * 2)                              # 230.26

date = "2025-05-15"
parts = date.split("-")       # ['2025', '05', '15']
print(parts[0])               # '2025'  (index ចាប់ពី 0)

# ---------- 5) Type casting ----------
print(int("42") + 1)          # 43
print(str(42) + "1")          # "421"  (បូក string = ភ្ជាប់)
print(round(3.14159, 2))      # 3.14

# ===== លំហាត់ =====
# ទិន្នន័យកខ្វក់ពីឯកសារ CSV:
raw_dept = "  it "
raw_salary = "$730.27"
raw_overtime_hours = "12"

# 1. សម្អាត raw_dept ឲ្យទៅជា "IT"
# 2. បំលែង raw_salary ទៅជា float
# 3. បំលែង raw_overtime_hours ទៅជា int ហើយគណនាប្រាក់ overtime = hours * 5
# 4. print: "Dept: IT | Salary: $730.27 | OT pay: $60 | Total: $790.27"
# 5. (បន្ថែម) print ថា total > 750 ឬអត់ (True/False)
