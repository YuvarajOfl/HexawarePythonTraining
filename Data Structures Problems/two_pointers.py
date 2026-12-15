def find_pair(scores, target):

    left = 0
    right = len(scores) - 1

    while left < right:

        total = scores[left] + scores[right]

        if total == target:
            return scores[left], scores[right]

        elif total < target:
            left += 1

        else:
            right -= 1

    return None



scores = [20, 30, 40, 50, 60, 70, 80]
target = 90

result = find_pair(scores, target)

print("Pair:", result)
