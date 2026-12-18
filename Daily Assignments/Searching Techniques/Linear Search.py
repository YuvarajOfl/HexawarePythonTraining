class Programs:
    def __init__(self):
        print("Welcome to Linear Search!")

    def linear_search(self, arr, target):
        for i in range(len(arr)):
            if arr[i] == target:
                return i
        return -1


p = Programs()

data = [3, 8, 15, 23, 42, 56, 78]

print("Found at index:", p.linear_search(data, 23))
print("Found at index:", p.linear_search(data, 99))