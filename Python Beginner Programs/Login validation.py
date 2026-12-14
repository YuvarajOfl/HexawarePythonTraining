username = input("Enter username: ")
password = input("Enter password: ")
if username == "admin":
 if password == "admin123":
 print("Login successful")
 else:
 print("Incorrect password")
else:
 print("Invalid username")
