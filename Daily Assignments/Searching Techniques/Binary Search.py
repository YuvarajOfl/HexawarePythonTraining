class Programs:
    def __init__(self):
        print("Welcome to Binary Search!")

    def binary_search(self, arr, target):
        low, high = 0, len(arr) - 1
        while low <= high:
            mid = (low + high) // 2
            if arr[mid] == target:
                return mid
            elif arr[mid] < target:
                low = mid + 1
            else:
                high = mid - 1
        return -1


p = Programs()

data = [3, 8, 15, 23, 42, 56, 78]

print("Found at index:", p.binary_search(data, 23))
print("Found at index:", p.binary_search(data, 99))