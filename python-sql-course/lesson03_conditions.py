# មេរៀនទី 3 — លក្ខខណ្ឌ (if / elif / else)
# រត់ឯកសារនេះ: python3 python-sql-course/lesson03_conditions.py

# ---------- 1) if ធម្មតា ----------
salary = 730.27
if salary > 500:
    print("ប្រាក់ខែលើស $500")      # ⚠️ ត្រូវចូលបន្ទាត់ (indent) 4 spaces

# ---------- 2) if / else ----------
attrition = "No"
if attrition == "Yes":
    print("បុគ្គលិកបានឈប់")
else:
    print("បុគ្គលិកនៅធ្វើការ")

# ---------- 3) if / elif / else ----------
score = 4.9
if score >= 4.5:
    level = "ពេញចិត្តខ្លាំង"
elif score >= 3:
    level = "ធម្មតា"
else:
    level = "មិនពេញចិត្ត"
print(f"Score {score} → {level}")

# ---------- 4) លក្ខខណ្ឌច្រើន (and / or) ----------
overtime = "Yes"
hours = 12
if overtime == "Yes" and hours > 10:
    print("ធ្វើ overtime ច្រើន")

traffic = "High"
weather = "Rainy"
if traffic == "High" or weather == "Rainy":
    print("ការដឹកជញ្ជូនអាចយឺត 🛵")

# ---------- 5) in — ពិនិត្យថាមាននៅក្នុងបញ្ជីឬអត់ ----------
city = "Siem Reap"
if city in ["Phnom Penh", "Siem Reap", "Battambang"]:
    print(f"{city} ជាទីក្រុងធំ")

# ---------- 6) Nested if (if ក្នុង if) ----------
payment = "ABA Pay"
amount = 120
if payment == "ABA Pay":
    if amount >= 100:
        print("ទទួលបានបញ្ចុះតម្លៃ 10%")
    else:
        print("ទូទាត់តាម ABA ប៉ុន្តែមិនគ្រប់ $100")

# ---------- 7) ពិនិត្យតម្លៃទទេ (ទិន្នន័យ CSV ច្រើនតែមាន) ----------
discount_text = ""
if discount_text == "":
    discount = 0
else:
    discount = float(discount_text)
print("Discount:", discount)

# ---------- 8) One-line if (ternary) ----------
status = "Senior" if hours > 10 else "Normal"
print(status)

# ===== លំហាត់ =====
# លំហាត់ 1: គណនានិទ្ទេស
#   ពិន្ទុ >= 90 → "A", >= 80 → "B", >= 70 → "C", >= 50 → "D", ក្រោមនោះ → "F"
#   សាកជាមួយ score = 85
#
# លំហាត់ 2: Salary band (ពី raw_hr_employees.csv)
#   monthly_salary >= 1500 → "High", >= 800 → "Medium", ក្រោមនោះ → "Low"
#   សាកជាមួយ raw_salary = "$730.27" (ត្រូវសម្អាត $ ជាមុនសិន!)
#
# លំហាត់ 3: Delivery fee
#   order_amount >= 20 → ដឹកឥតគិតថ្លៃ ($0)
#   បើមិនដល់ $20 ហើយ weather == "Rainy" → $2
#   ករណីផ្សេង → $1
#   print: "Order $15.50 | Rainy | Fee: $2"
