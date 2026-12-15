from collections import deque


def learning_order(graph):

    indegree = {course: 0 for course in graph}

    for course in graph:
        for neighbour in graph[course]:
            indegree[neighbour] += 1

    queue = deque()

    for course in indegree:
        if indegree[course] == 0:
            queue.append(course)

    order = []

    while queue:

        course = queue.popleft()
        order.append(course)

        for neighbour in graph[course]:

            indegree[neighbour] -= 1

            if indegree[neighbour] == 0:
                queue.append(neighbour)

    if len(order) != len(graph):
        return "Circular prerequisite detected"

    return order



graph = {
    "Python": ["FastAPI"],
    "SQL": ["FastAPI"],
    "FastAPI": ["Full Stack"],
    "React": ["Full Stack"],
    "Full Stack": []
}

print("Learning order:", learning_order(graph))
