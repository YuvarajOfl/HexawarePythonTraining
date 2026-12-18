CREATE DATABASE subquery_demo;

USE subquery_demo;

CREATE TABLE department (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(50)
);

CREATE TABLE employee (
    id INT PRIMARY KEY,
    name VARCHAR(50),
    salary INT,
    dept_id INT,
    FOREIGN KEY (dept_id)
        REFERENCES department(dept_id)
);

INSERT INTO department VALUES
(101, 'IT'),
(102, 'HR'),
(103, 'Finance'),
(104, 'Sales');

INSERT INTO employee VALUES
(1, 'Rahul', 30000, 101),
(2, 'Priya', 50000, 102),
(3, 'Ravi', 40000, 101),
(4, 'Sneha', 60000, 103),
(5, 'Kiran', 20000, 102);

SELECT * FROM employee;

SELECT * FROM department;

SELECT * FROM employee
WHERE salary = (
 SELECT MAX(salary) FROM employee
);

SELECT name, salary FROM employee
WHERE salary > (
 SELECT AVG(salary) FROM employee
);

SELECT * FROM employee
WHERE salary = (
 SELECT MIN(salary) FROM employee
);

SELECT name, dept_id FROM employee
WHERE dept_id IN (
 SELECT dept_id FROM department
 WHERE dept_name IN ('IT', 'HR')
);

SELECT name FROM employee
WHERE dept_id NOT IN (
 SELECT dept_id FROM department
 WHERE dept_name = 'IT'
);

SELECT d.dept_name FROM department d
WHERE EXISTS (
 SELECT 1 FROM employee e
 WHERE e.dept_id = d.dept_id
);

SELECT d.dept_name FROM department d
WHERE NOT EXISTS (
 SELECT 1 FROM employee e
 WHERE e.dept_id = d.dept_id
);

SELECT name, salary FROM employee
WHERE salary > ANY (
 SELECT salary FROM employee
 WHERE dept_id = 101
);

SELECT name, salary FROM employee
WHERE salary > ALL (
 SELECT salary FROM employee
 WHERE dept_id = 101
);

SELECT name, salary FROM employee
WHERE salary > (
 SELECT AVG(salary) FROM employee
 WHERE dept_id = (
 SELECT dept_id FROM department
 WHERE dept_name = 'IT'
 )
);

SELECT dept_id FROM department
WHERE dept_name = 'IT';
SELECT AVG(salary) FROM employee
WHERE dept_id = 101;

SELECT * FROM employee
WHERE dept_id IN (
 SELECT dept_id FROM department
 WHERE dept_name IN ('IT', 'HR')
);




-- Q1. Find the employee with the lowest salary
SELECT *
FROM employee
WHERE salary = (
    SELECT MIN(salary)
    FROM employee
);


-- Q2. Find employees earning below the average salary
SELECT *
FROM employee
WHERE salary < (
    SELECT AVG(salary)
    FROM employee
);


-- Q3. Find employees earning more than Rahul
SELECT *
FROM employee
WHERE salary > (
    SELECT salary
    FROM employee
    WHERE name = 'Rahul'
);


-- Q4. Find employees working in the HR department
SELECT *
FROM employee
WHERE dept_id = (
    SELECT dept_id
    FROM department
    WHERE dept_name = 'HR'
);


-- Q5. Find employees working in IT or Finance departments
SELECT *
FROM employee
WHERE dept_id IN (
    SELECT dept_id
    FROM department
    WHERE dept_name IN ('IT', 'Finance')
);


-- Q6. Find departments that do not have any employees
SELECT d.*
FROM department d
WHERE NOT EXISTS (
    SELECT 1
    FROM employee e
    WHERE e.dept_id = d.dept_id
);


-- Q7. Find employees earning more than ANY HR employee
SELECT *
FROM employee
WHERE salary > ANY (
    SELECT salary
    FROM employee
    WHERE dept_id = (
        SELECT dept_id
        FROM department
        WHERE dept_name = 'HR'
    )
);


-- Q8. Find employees earning more than ALL HR employees
SELECT *
FROM employee
WHERE salary > ALL (
    SELECT salary
    FROM employee
    WHERE dept_id = (
        SELECT dept_id
        FROM department
        WHERE dept_name = 'HR'
    )
);


-- Q9. Find the second-highest distinct salary
SELECT MAX(salary) AS second_highest_salary
FROM employee
WHERE salary < (
    SELECT MAX(salary)
    FROM employee
);


-- Q10. Find employees having the same salary as Ravi
SELECT *
FROM employee
WHERE salary = (
    SELECT salary
    FROM employee
    WHERE name = 'Ravi'
);


-- Q11. Find employees earning the highest salary
SELECT *
FROM employee
WHERE salary = (
    SELECT MAX(salary)
    FROM employee
);


-- Q12. Find employees earning equal to or above the average salary
SELECT *
FROM employee
WHERE salary >= (
    SELECT AVG(salary)
    FROM employee
);


-- Q13. Find employees who are not working in the IT department
SELECT *
FROM employee
WHERE dept_id NOT IN (
    SELECT dept_id
    FROM department
    WHERE dept_name = 'IT'
);


-- Q14. Find departments that have at least one employee
SELECT d.*
FROM department d
WHERE EXISTS (
    SELECT 1
    FROM employee e
    WHERE e.dept_id = d.dept_id
);


-- Q15. Find employees earning less than ANY IT employee
SELECT *
FROM employee
WHERE salary < ANY (
    SELECT salary
    FROM employee
    WHERE dept_id = (
        SELECT dept_id
        FROM department
        WHERE dept_name = 'IT'
    )
);


-- Q16. Find employees earning less than ALL IT employees
SELECT *
FROM employee
WHERE salary < ALL (
    SELECT salary
    FROM employee
    WHERE dept_id = (
        SELECT dept_id
        FROM department
        WHERE dept_name = 'IT'
    )
);


-- Q17. Find employees earning more than the average salary of the IT department
SELECT *
FROM employee
WHERE salary > (
    SELECT AVG(salary)
    FROM employee
    WHERE dept_id = (
        SELECT dept_id
        FROM department
        WHERE dept_name = 'IT'
    )
);


-- Q18. Find employees working in the same department as Priya
SELECT *
FROM employee
WHERE dept_id = (
    SELECT dept_id
    FROM employee
    WHERE name = 'Priya'
);


-- Q19. Find departments that do not have any employees using NOT IN
SELECT *
FROM department
WHERE dept_id NOT IN (
    SELECT dept_id
    FROM employee
    WHERE dept_id IS NOT NULL
);


-- Q20. Find employees earning more than their own department's average salary
SELECT e.*
FROM employee e
WHERE e.salary > (
    SELECT AVG(x.salary)
    FROM employee x
    WHERE x.dept_id = e.dept_id
);
