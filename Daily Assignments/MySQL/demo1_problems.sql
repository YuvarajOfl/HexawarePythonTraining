-- Connect and explore MySQL
#Create, inspect and select a database
CREATE DATABASE IF NOT EXISTS EmployeeDB;
SHOW DATABASES;
USE EmployeeDB;
SELECT DATABASE();


-- Create tables and constraints
#Parent Table
CREATE TABLE Department (
 dept_id INT PRIMARY KEY,
 dept_name VARCHAR(50) NOT NULL UNIQUE
) ENGINE=InnoDB;


#Employee Table
CREATE TABLE Employee (
 eid INT PRIMARY KEY AUTO_INCREMENT,
 name VARCHAR(100) NOT NULL,
 age INT NOT NULL CHECK (age BETWEEN 18 AND 65),
 salary DECIMAL(10,2) NOT NULL CHECK (salary >= 0),
 designation VARCHAR(50) NOT NULL,
 dept_id INT,
 manager_id INT,
 joining_date DATE NOT NULL,
 email VARCHAR(100) UNIQUE,
 FOREIGN KEY (dept_id) REFERENCES Department(dept_id),
 FOREIGN KEY (manager_id) REFERENCES Employee(eid)
) ENGINE=InnoDB;


#Inspect the Tables and Metadata
SHOW TABLES;
DESC Employee;
SHOW CREATE TABLE Employee;


-- Insert Sample Dataset
INSERT INTO Department VALUES
(10,'Engineering'), (20,'Quality Assurance'),
(30,'Operations'), (40,'Finance');
INSERT INTO Employee
(eid,name,age,salary,designation,dept_id,manager_id,
 joining_date,email)
VALUES
(1,'Kiran',30,60000,'Manager',10,NULL,
 '2021-01-10','kiran@example.com'),
(2,'Arjun',35,75000,'Manager',30,NULL,
 '2020-03-15','arjun@example.com');
INSERT INTO Employee
(eid,name,age,salary,designation,dept_id,manager_id,
 joining_date,email)
VALUES
(3,'Rahul',25,35000,'Developer',10,1,
 '2023-06-01','rahul@example.com'),
(4,'Priya',28,45000,'Tester',20,1,
 '2022-08-12','priya@example.com'),
(5,'Sneha',24,30000,'Developer',10,1,
 '2024-01-08',NULL),
(6,'Meera',29,50000,'Analyst',NULL,2,
 '2022-11-05','meera@example.com');


-- Transaction --CREATE: insert new records
#Insert one new employee
START TRANSACTION;
INSERT INTO Employee
(name,age,salary,designation,dept_id,joining_date)
VALUES ('Anita',26,38000,'Tester',20,'2025-01-10');
SELECT LAST_INSERT_ID() AS new_id;
ROLLBACK;


#Insert several employees at once
START TRANSACTION;
INSERT INTO Employee
(name,age,salary,designation,joining_date)
VALUES
('Varun',25,32000,'Developer','2025-02-01'),
('Neha',27,42000,'Tester','2025-02-02');
SELECT ROW_COUNT() AS inserted_rows;
ROLLBACK;


#Insert a row from another table
CREATE TEMPORARY TABLE ManagerNames (name VARCHAR(100));
INSERT INTO ManagerNames (name)
SELECT name FROM Employee WHERE designation='Manager';
SELECT * FROM ManagerNames;
DROP TEMPORARY TABLE ManagerNames;

-- READ: retrieve records
#Read all rows and all columns
SELECT * FROM Employee ORDER BY eid;


#Select only required columns
SELECT name, salary FROM Employee ORDER BY eid;


#Read by primary key
SELECT * FROM Employee WHERE eid = 3;


#Read by name
SELECT * FROM Employee WHERE name = 'Priya';


#Rename output columns and calculate values
SELECT name AS employee_name,
       salary * 12 AS annual_salary
FROM Employee WHERE eid = 3;


-- Filter with comparison and logic
#Greater than and greater than or equal
SELECT name FROM Employee WHERE salary >= 45000;


#AND: both conditions must be true
SELECT name FROM Employee
WHERE age > 25 AND salary > 40000;


#OR and explicit parentheses
SELECT name FROM Employee
WHERE (designation='Manager' OR designation='Developer')
 AND salary >= 35000;
 
#NOT: reverse a predicate
SELECT name FROM Employee WHERE NOT designation='Manager';


-- Filter ranges, lists and patterns
#BETWEEN: inclusive range
SELECT name, salary FROM Employee
WHERE salary BETWEEN 30000 AND 50000;


#IN and NOT IN
SELECT name, designation FROM Employee
WHERE designation IN ('Manager','Tester');


#LIKE with percent wildcard
SELECT name FROM Employee WHERE name LIKE 'S%';
SELECT name FROM Employee WHERE name LIKE '%a';
SELECT name FROM Employee WHERE name LIKE '%ra%';


#LIKE with underscore wildcard
SELECT name FROM Employee WHERE name LIKE '_a%';


# Combine filtering and date ranges
SELECT name, joining_date FROM Employee
WHERE joining_date >= '2022-01-01'
 AND joining_date < '2023-01-01';
 

-- NULL and SQL functions
#Find missing values
SELECT name FROM Employee WHERE email IS NULL;
SELECT name FROM Employee WHERE dept_id IS NOT NULL;


#COALESCE: replace NULL for display
SELECT name, COALESCE(email, 'Not provided') AS contact
FROM Employee WHERE eid = 5;


-- Problem 25: String functions - UPPER, LOWER, CHAR_LENGTH, CONCAT.
SELECT
    UPPER(name) AS upper_name,
    LOWER(name) AS lower_name,
    CHAR_LENGTH(name) AS name_length,
    CONCAT(name, ' - ', designation) AS employee_label
FROM Employee
WHERE eid = 3;


-- Problem 26: Numeric and date functions - ROUND, YEAR, CURRENT_DATE.
SELECT
    ROUND(salary * 1.075, 2) AS proposed_salary,
    YEAR(joining_date) AS joined_year
FROM Employee
WHERE eid = 3;

SELECT CURRENT_DATE() AS today;


-- ================================================================
-- TOPIC 11: SORTING, PAGINATION AND DISTINCT
-- Problem 27: Sort by one column (highest salary first).
-- ================================================================

SELECT name, salary
FROM Employee
ORDER BY salary DESC;


-- Problem 28: Sort by multiple columns.
SELECT name, designation, salary
FROM Employee
ORDER BY designation ASC, salary DESC, eid ASC;


-- Problem 29: Get the top three salaries.
SELECT name, salary
FROM Employee
ORDER BY salary DESC, eid ASC
LIMIT 3;


-- Problem 30: Pagination using LIMIT and OFFSET (page size 2, page 2).
SELECT eid, name
FROM Employee
ORDER BY eid
LIMIT 2 OFFSET 2;


-- Problem 31: DISTINCT values.
SELECT DISTINCT designation
FROM Employee
ORDER BY designation;


-- ================================================================
-- TOPIC 12: UPDATE OPERATIONS
-- Problem 32: Update one employee by ID, verify, then ROLLBACK.
-- ================================================================

START TRANSACTION;
SELECT eid, name, salary FROM Employee WHERE eid = 3;
UPDATE Employee
SET salary = 50000
WHERE eid = 3;
SELECT eid, name, salary FROM Employee WHERE eid = 3;
ROLLBACK;


-- Problem 33: Update multiple columns for one employee.
START TRANSACTION;
UPDATE Employee
SET age = 29,
    salary = 55000,
    designation = 'Senior Tester'
WHERE eid = 4;
SELECT * FROM Employee WHERE eid = 4;
ROLLBACK;


-- Problem 34: Increase salary for all Developers.
START TRANSACTION;
UPDATE Employee
SET salary = salary + 5000
WHERE designation = 'Developer';
SELECT name, salary
FROM Employee
WHERE designation = 'Developer';
ROLLBACK;


-- ================================================================
-- TOPIC 13: DELETE OPERATIONS
-- Problem 35: Delete one employee by primary key, then ROLLBACK.
-- ================================================================

START TRANSACTION;
SELECT * FROM Employee WHERE eid = 5;
DELETE FROM Employee WHERE eid = 5;
SELECT COUNT(*) AS employees_remaining FROM Employee;
ROLLBACK;


-- Problem 36: Delete employees by condition (preview, delete, rollback).
START TRANSACTION;
SELECT eid, name
FROM Employee
WHERE salary < 40000;
DELETE FROM Employee
WHERE eid IN (3, 5);
SELECT COUNT(*) AS employees_remaining FROM Employee;
ROLLBACK;


-- Problem 37: Delete all rows from a disposable lab table.
CREATE TABLE Employee_DeleteLab (
    eid INT PRIMARY KEY
);
INSERT INTO Employee_DeleteLab
SELECT eid FROM Employee;

START TRANSACTION;
DELETE FROM Employee_DeleteLab
WHERE eid IN (1, 2, 3, 4, 5, 6);
SELECT COUNT(*) AS remaining_rows FROM Employee_DeleteLab;
ROLLBACK;

DROP TABLE Employee_DeleteLab;


-- ================================================================
-- TOPIC 14: DDL AND SCHEMA CHANGES
-- Problem 38: Create a lab table, add a column and modify a column.
-- DDL may implicitly commit; these operations use a separate lab table.
-- ================================================================

CREATE TABLE Employee_Lab (
    eid INT PRIMARY KEY,
    name VARCHAR(50) NOT NULL
);

ALTER TABLE Employee_Lab
ADD email VARCHAR(100);

ALTER TABLE Employee_Lab
MODIFY name VARCHAR(150) NOT NULL;

DESC Employee_Lab;


-- Problem 39: Rename a column, drop a column and rename a table.
ALTER TABLE Employee_Lab
RENAME COLUMN name TO emp_name;

ALTER TABLE Employee_Lab
DROP COLUMN email;

RENAME TABLE Employee_Lab TO EmployeeDetails_Lab;

DESC EmployeeDetails_Lab;


-- Problem 40: TRUNCATE and DROP (lab table only).
TRUNCATE TABLE EmployeeDetails_Lab;
DROP TABLE EmployeeDetails_Lab;


-- ================================================================
-- TOPIC 15: AGGREGATE FUNCTIONS AND GROUP BY
-- Problem 41: COUNT, SUM, AVG, MIN and MAX.
-- ================================================================

SELECT
    COUNT(*) AS total_employees,
    COUNT(email) AS email_count,
    SUM(salary) AS total_salary,
    AVG(salary) AS average_salary,
    MIN(salary) AS minimum_salary,
    MAX(salary) AS maximum_salary
FROM Employee;


-- Problem 42: Count and total salary per designation.
SELECT
    designation,
    COUNT(*) AS total,
    SUM(salary) AS salary_total
FROM Employee
GROUP BY designation
ORDER BY designation;


-- Problem 43: WHERE versus HAVING.
SELECT
    designation,
    COUNT(*) AS total
FROM Employee
WHERE salary >= 30000
GROUP BY designation
HAVING COUNT(*) > 1;


-- ================================================================
-- TOPIC 16: RELATIONSHIPS AND FOREIGN KEYS
-- Problem 44: Inspect foreign-key metadata.
-- ================================================================

SHOW CREATE TABLE Employee;


-- Problem 45: Find employees without departments.
SELECT eid, name
FROM Employee
WHERE dept_id IS NULL;


-- ================================================================
-- TOPIC 17: INNER JOIN AND LEFT JOIN
-- Problem 46: INNER JOIN - only matching employee/department rows.
-- ================================================================

SELECT
    e.name,
    d.dept_name
FROM Employee e
INNER JOIN Department d
    ON e.dept_id = d.dept_id
ORDER BY e.eid;


-- Problem 47: LEFT JOIN - keep every employee, including unassigned employees.
SELECT
    e.name,
    d.dept_name
FROM Employee e
LEFT JOIN Department d
    ON e.dept_id = d.dept_id
ORDER BY e.eid;


-- ================================================================
-- TOPIC 18: RIGHT JOIN, SELF JOIN, CROSS JOIN AND FULL OUTER JOIN
-- Problem 48: RIGHT JOIN - keep every department.
-- ================================================================

SELECT
    e.name,
    d.dept_name
FROM Employee e
RIGHT JOIN Department d
    ON e.dept_id = d.dept_id
ORDER BY d.dept_id, e.eid;


-- Problem 49: SELF JOIN - employee and manager names.
SELECT
    e.name AS employee,
    m.name AS manager
FROM Employee e
LEFT JOIN Employee m
    ON e.manager_id = m.eid
ORDER BY e.eid;


-- Problem 50: CROSS JOIN - count all possible employee/department pairs.
SELECT COUNT(*) AS combinations
FROM Employee
CROSS JOIN Department;


-- Problem 51: Emulate FULL OUTER JOIN in MySQL using LEFT JOIN + unmatched RIGHT JOIN rows.
SELECT e.name, d.dept_name
FROM Employee e
LEFT JOIN Department d
    ON e.dept_id = d.dept_id

UNION ALL

SELECT e.name, d.dept_name
FROM Employee e
RIGHT JOIN Department d
    ON e.dept_id = d.dept_id
WHERE e.eid IS NULL;


-- ================================================================
-- TOPIC 19: SUBQUERIES AND EXISTS
-- Problem 52: Employees earning above the company average.
-- ================================================================

SELECT name, salary
FROM Employee
WHERE salary > (SELECT AVG(salary) FROM Employee);


-- Problem 53: Find the second-highest distinct salary.
SELECT MAX(salary) AS second_highest_salary
FROM Employee
WHERE salary < (SELECT MAX(salary) FROM Employee);


-- Problem 54: IN with a subquery - employees in Engineering or Operations.
SELECT name
FROM Employee
WHERE dept_id IN (
    SELECT dept_id
    FROM Department
    WHERE dept_name IN ('Engineering', 'Operations')
);


-- Problem 55: EXISTS - departments that have employees.
SELECT d.dept_name
FROM Department d
WHERE EXISTS (
    SELECT 1
    FROM Employee e
    WHERE e.dept_id = d.dept_id
);


-- Problem 56: NOT EXISTS - departments without employees.
SELECT d.dept_name
FROM Department d
WHERE NOT EXISTS (
    SELECT 1
    FROM Employee e
    WHERE e.dept_id = d.dept_id
);


-- ================================================================
-- TOPIC 20: SET OPERATIONS AND CASE
-- Problem 57: UNION - remove duplicate result rows.
-- ================================================================

SELECT eid, name
FROM Employee
WHERE designation = 'Manager'
UNION
SELECT eid, name
FROM Employee
WHERE salary >= 60000;


-- Problem 58: UNION ALL - preserve duplicate result rows.
SELECT eid, name
FROM Employee
WHERE designation = 'Manager'
UNION ALL
SELECT eid, name
FROM Employee
WHERE salary >= 60000;


-- Problem 59: CASE - assign salary categories.
SELECT
    name,
    salary,
    CASE
        WHEN salary >= 60000 THEN 'High'
        WHEN salary >= 40000 THEN 'Medium'
        ELSE 'Entry'
    END AS salary_band
FROM Employee
ORDER BY eid;


-- ================================================================
-- TOPIC 21: TRANSACTIONS AND ACID
-- Problem 60: ROLLBACK - undo an uncommitted change.
-- ================================================================

START TRANSACTION;
UPDATE Employee
SET salary = salary + 1000
WHERE eid = 3;
ROLLBACK;

SELECT salary
FROM Employee
WHERE eid = 3;


-- Problem 61: SAVEPOINT - partially undo a transaction.
START TRANSACTION;
UPDATE Employee
SET salary = 36000
WHERE eid = 3;

SAVEPOINT first_change;

UPDATE Employee
SET salary = 46000
WHERE eid = 4;

ROLLBACK TO SAVEPOINT first_change;

SELECT eid, salary
FROM Employee
WHERE eid IN (3, 4);

ROLLBACK;


-- Problem 62: COMMIT - permanently save changes on a disposable lab copy.
CREATE TABLE CommitLab (
    eid INT PRIMARY KEY,
    salary DECIMAL(10,2)
);

INSERT INTO CommitLab
SELECT eid, salary
FROM Employee;

START TRANSACTION;
UPDATE CommitLab
SET salary = salary + 1000
WHERE eid = 3;
COMMIT;

SELECT * FROM CommitLab WHERE eid = 3;
DROP TABLE CommitLab;


-- ================================================================
-- TOPIC 22: INDEXES AND QUERY PERFORMANCE
-- Problem 63: Inspect existing indexes.
-- ================================================================

SHOW INDEX FROM Employee;


-- Problem 64: Create an index on salary and inspect the query plan.
CREATE INDEX idx_employee_salary
ON Employee(salary);

EXPLAIN
SELECT name, salary
FROM Employee
WHERE salary >= 50000;


-- Problem 65: Create a composite index and inspect the query plan.
CREATE INDEX idx_employee_role_salary
ON Employee(designation, salary);

EXPLAIN
SELECT name
FROM Employee
WHERE designation = 'Developer'
  AND salary > 30000;


-- Problem 66: Remove the practice indexes.
DROP INDEX idx_employee_salary ON Employee;
DROP INDEX idx_employee_role_salary ON Employee;


-- ================================================================
-- TOPIC 23: VIEWS AND COMMON TABLE EXPRESSIONS (CTEs)
-- Problem 67: Create and query a view.
-- ================================================================

CREATE OR REPLACE VIEW EmployeeSummary AS
SELECT
    e.eid,
    e.name,
    e.salary,
    d.dept_name
FROM Employee e
LEFT JOIN Department d
    ON e.dept_id = d.dept_id;

SELECT * FROM EmployeeSummary ORDER BY eid;


-- Problem 68: Filter the view.
SELECT name, salary
FROM EmployeeSummary
WHERE salary >= 60000;


-- Problem 69: Use a Common Table Expression (CTE).
WITH HighSalary AS (
    SELECT name, salary
    FROM Employee
    WHERE salary >= 50000
)
SELECT *
FROM HighSalary
ORDER BY salary DESC;


-- Problem 70: Remove the practice view.
DROP VIEW EmployeeSummary;


-- ================================================================
-- TOPIC 24: WINDOW FUNCTIONS AND RANKING
-- Problem 71: ROW_NUMBER and DENSE_RANK by salary.
-- ================================================================

SELECT
    name,
    salary,
    ROW_NUMBER() OVER (ORDER BY salary DESC, eid) AS row_num,
    DENSE_RANK() OVER (ORDER BY salary DESC) AS salary_rank
FROM Employee
ORDER BY salary DESC, eid;


-- Problem 72: Compare each employee salary with the average for their designation.
SELECT
    name,
    designation,
    salary,
    AVG(salary) OVER (PARTITION BY designation) AS role_avg
FROM Employee
ORDER BY eid;


-- Problem 73: Highest-paid employee per designation using CTE + ROW_NUMBER.
WITH ranked AS (
    SELECT
        name,
        designation,
        salary,
        ROW_NUMBER() OVER (
            PARTITION BY designation
            ORDER BY salary DESC, eid
        ) AS rn
    FROM Employee
)
SELECT name, designation, salary
FROM ranked
WHERE rn = 1;


-- ================================================================
-- TOPIC 25: STORED PROCEDURES AND PARAMETERS
-- Problem 74: Create and call a procedure to get all employees.
-- DELIMITER is a Workbench/client directive.
-- ================================================================

DELIMITER //

CREATE PROCEDURE GetAllEmployees()
BEGIN
    SELECT eid, name, salary
    FROM Employee
    ORDER BY eid;
END //

DELIMITER ;

CALL GetAllEmployees();


-- Problem 75: Procedure with an IN parameter.
DELIMITER //

CREATE PROCEDURE GetEmployeeById(IN p_eid INT)
BEGIN
    SELECT *
    FROM Employee
    WHERE eid = p_eid;
END //

DELIMITER ;

CALL GetEmployeeById(3);


-- Problem 76: Procedure with an OUT parameter.
DELIMITER //

CREATE PROCEDURE GetEmployeeCount(OUT p_count INT)
BEGIN
    SELECT COUNT(*) INTO p_count
    FROM Employee;
END //

DELIMITER ;

CALL GetEmployeeCount(@total);
SELECT @total AS total_employees;


-- Clean up stored procedures after practice.
DROP PROCEDURE GetAllEmployees;
DROP PROCEDURE GetEmployeeById;
DROP PROCEDURE GetEmployeeCount;
