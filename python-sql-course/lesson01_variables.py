# មេរៀនទី 1 — Variable និង Data Types
# រត់ឯកសារនេះ: python3 python-sql-course/lesson01_variables.py

# 1) Variable = ប្រអប់សម្រាប់ទុកតម្លៃ
name = "Kimheng"       # str   (អក្សរ)
age = 22               # int   (ចំនួនគត់)
salary = 730.27        # float (ចំនួនទសភាគ)
is_student = True      # bool  (True / False)

# 2) បង្ហាញតម្លៃ
print(name)
print(age)

# 3) ពិនិត្យប្រភេទ
print(type(name))
print(type(salary))

# 4) f-string — ដាក់ variable ចូលក្នុងប្រយោគ
print(f"ឈ្មោះ {name} អាយុ {age} ឆ្នាំ ប្រាក់ខែ ${salary}")

# ===== លំហាត់ (សរសេរកូដរបស់អ្នកខាងក្រោម) =====
# 1. បង្កើត variable: product = "Laptop", price = 115.13, quantity = 2
# 2. គណនា total = price * quantity
# 3. print ចេញ: "Laptop ចំនួន 2 សរុប $230.26"
