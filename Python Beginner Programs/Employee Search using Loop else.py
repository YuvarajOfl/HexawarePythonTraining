employees = [101, 102, 103, 104, 105]
search_id = int(input("Enter employee ID: "))
for eid in employees:
    if eid == search_id:
        print("Employee found")
        break
else:
    print("Employee not found")
