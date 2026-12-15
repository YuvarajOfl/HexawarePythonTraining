class HashTable:

    def __init__(self, size):
        self.size = size
        self.table = [[] for _ in range(size)]

    def hash_function(self, key):
        return key % self.size

    def insert(self, key, value):

        index = self.hash_function(key)

        for i, (sid, name) in enumerate(self.table[index]):

            if sid == key:
                self.table[index][i] = (key, value)
                return

        self.table[index].append((key, value))

    def search(self, key):

        index = self.hash_function(key)

        for sid, name in self.table[index]:

            if sid == key:
                return name

        return None

    def display(self):

        for i, bucket in enumerate(self.table):
            print(i, ":", bucket)



data = {
    101: "Rahul",
    106: "Priya",
    102: "Kiran",
    111: "Anjali",
    103: "Arjun"
}

students = HashTable(5)

for key, value in data.items():
    students.insert(key, value)

students.display()

print("Search 106:", students.search(106))
print("Search 110:", students.search(110))
