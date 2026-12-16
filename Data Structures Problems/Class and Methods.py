class Programs:
    def __init__(self):
        print("Welcome to Math Class!")

    def add(self, a, b):
        return a + b

    def sub(self, a, b):
        return a - b

    def mul(self, a, b):
        return a * b

    def div(self, a, b):
        if b == 0:
            return "Error: Cannot divide by zero"
        return a / b 

    def mod(self, a, b):
        if b == 0:
            return "Error: Cannot take modulus by zero"
        return a % b



p = Programs()

print("Addition:", p.add(10, 5))
print("Subtraction:", p.sub(10, 5))
print("Multiplication:", p.mul(10, 5))
print("Division:", p.div(10, 5))
print("Modulus:", p.mod(10, 3))
