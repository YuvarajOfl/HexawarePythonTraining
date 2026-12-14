company = "ABC Technologies" # Global variable
def employee():
    name = "Ravi" # Local variable
    print("Employee:", name)
    print("Company:", company)
def update_company():
    global company
    company = "XYZ Technologies"
employee()
update_company()
print("Updated company:", company)
