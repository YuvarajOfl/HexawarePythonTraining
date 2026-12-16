-- SETUP: CREATE DATABASE AND SELECT IT

#Create the practice database
CREATE DATABASE IF NOT EXISTS sql_training;


#Select the practice database
USE sql_training;


#Check the selected database
SELECT DATABASE();


#Show databases
SHOW DATABASES;


-- SETUP: CREATE TABLES

#Create the departments table
CREATE TABLE departments (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(30) NOT NULL UNIQUE
) ENGINE=InnoDB;


#Create the employees table
CREATE TABLE employees (
    emp_id INT PRIMARY KEY,
    emp_name VARCHAR(50) NOT NULL,
    dept_id INT,
    salary DECIMAL(10,2) NOT NULL CHECK (salary >= 0),
    city VARCHAR(40),
    FOREIGN KEY (dept_id) REFERENCES departments(dept_id)
) ENGINE=InnoDB;


-- SETUP: INSERT SAMPLE RECORDS

#Insert department records
INSERT INTO departments (dept_id, dept_name) VALUES
(1, 'IT'), (2, 'HR'), (3, 'Finance'), (4, 'Sales');


#Insert employee records
INSERT INTO employees
(emp_id, emp_name, dept_id, salary, city) VALUES
(101, 'Asha', 1, 60000, 'Bangalore'),
(102, 'Ravi', 2, 45000, 'Mysore'),
(103, 'Neha', 1, 75000, 'Bangalore'),
(104, 'Kiran', 3, 50000, 'Pune'),
(105, 'Meera', 2, 55000, 'Bangalore'),
(106, 'Arjun', NULL, 40000, NULL);


#Display all employees
SELECT * FROM employees ORDER BY emp_id;


-- DDL: CREATE AND INSPECT TABLES

#Create a separate table for DDL practice
CREATE TABLE emp_schema (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE,
    age INT CHECK (age >= 18),
    salary DECIMAL(10,2) DEFAULT 30000.00,
    city VARCHAR(40) DEFAULT 'Bangalore'
) ENGINE=InnoDB;


#Show all tables
SHOW TABLES;


#Describe the emp_schema table
DESCRIBE emp_schema;


#Show the complete table definition
SHOW CREATE TABLE emp_schema;


-- DDL: ALTER TABLE

#Add a phone column
ALTER TABLE emp_schema ADD phone VARCHAR(15);


#Change the phone column size
ALTER TABLE emp_schema MODIFY phone VARCHAR(20);


#Rename phone column to mobile
ALTER TABLE emp_schema RENAME COLUMN phone TO mobile;


#Describe the table after changing columns
DESCRIBE emp_schema;


#Set a default city value
ALTER TABLE emp_schema ALTER COLUMN city SET DEFAULT 'Pune';


#Remove the default city value
ALTER TABLE emp_schema ALTER COLUMN city DROP DEFAULT;


#Add a salary check constraint
ALTER TABLE emp_schema ADD CONSTRAINT chk_salary CHECK (salary >= 0);


#Drop the salary check constraint
ALTER TABLE emp_schema DROP CHECK chk_salary;


#Remove the mobile column
ALTER TABLE emp_schema DROP COLUMN mobile;


#Rename the table
RENAME TABLE emp_schema TO emp_schema_v2;


#Show tables after renaming
SHOW TABLES;


#Rename the table back to its original name
RENAME TABLE emp_schema_v2 TO emp_schema;


-- DDL: TRUNCATE, DROP, VIEW AND INDEX

#Insert one sample row into emp_schema
INSERT INTO emp_schema (name, age) VALUES ('Demo', 25);


#Count rows before truncating
SELECT COUNT(*) FROM emp_schema;


#Remove all rows from emp_schema
TRUNCATE TABLE emp_schema;


#Count rows after truncating
SELECT COUNT(*) FROM emp_schema;


#Drop the practice table
DROP TABLE emp_schema;


#Show tables after dropping emp_schema
SHOW TABLES;


#Create a view for employees earning 60000 or more
CREATE VIEW high_earners AS
SELECT emp_id, emp_name, salary
FROM employees WHERE salary >= 60000;


#Read data from the view
SELECT * FROM high_earners ORDER BY emp_id;


#Drop the view
DROP VIEW high_earners;


#Create an index on employee salary
CREATE INDEX idx_emp_salary ON employees(salary);


#Show indexes of employees table
SHOW INDEX FROM employees;


#Drop the salary index
DROP INDEX idx_emp_salary ON employees;


-- DDL VS DML: DELETE, TRUNCATE AND DROP

#Preview employee 106 before deleting
SELECT * FROM employees WHERE emp_id = 106;


#Start a transaction
START TRANSACTION;


#Delete employee 106
DELETE FROM employees WHERE emp_id = 106;


#Undo the delete operation
ROLLBACK;


#Example only: truncate the employees table
-- TRUNCATE TABLE employees;


#Example only: drop the employees table
-- DROP TABLE employees;


-- DML: INSERT RECORDS

#Start a transaction for insert practice
START TRANSACTION;


#Insert one employee
INSERT INTO employees
(emp_id, emp_name, dept_id, salary, city)
VALUES (107, 'Vijay', 1, 48000, 'Bangalore');


#Insert multiple employees
INSERT INTO employees
(emp_id, emp_name, dept_id, salary, city) VALUES
(108, 'Divya', 2, 52000, 'Mysore'),
(109, 'Suman', NULL, 42000, NULL);


#Check the inserted employees
SELECT emp_id, emp_name, salary
FROM employees WHERE emp_id >= 107
ORDER BY emp_id;


#Undo the insert practice
ROLLBACK;


-- DML: UPDATE AND DELETE

#Check employee 101 before updating
SELECT * FROM employees WHERE emp_id = 101;


#Start a transaction for update practice
START TRANSACTION;


#Update employee salary
UPDATE employees SET salary = 65000 WHERE emp_id = 101;


#Update employee city and department
UPDATE employees SET city = 'Mysore', dept_id = 2
WHERE emp_id = 101;


#Check the updated employee
SELECT * FROM employees WHERE emp_id = 101;


#Undo the update practice
ROLLBACK;


#Start a transaction for delete practice
START TRANSACTION;


#Delete employee 106
DELETE FROM employees WHERE emp_id = 106;


#Count remaining employees
SELECT COUNT(*) AS remaining FROM employees;


#Undo the delete operation
ROLLBACK;


#Count employees after rollback
SELECT COUNT(*) AS restored FROM employees;


-- DML: INSERT SELECT, UPSERT AND REPLACE

#Create an archive table using employees structure
CREATE TABLE employee_archive LIKE employees;


#Copy employees earning 60000 or more into archive
INSERT INTO employee_archive
SELECT * FROM employees WHERE salary >= 60000;


#Display archived employees
SELECT emp_id, emp_name FROM employee_archive ORDER BY emp_id;


#Start a transaction for duplicate key update
START TRANSACTION;


#Insert or update employee 101
INSERT INTO employees
(emp_id, emp_name, dept_id, salary, city)
VALUES (101, 'Asha', 1, 62000, 'Bangalore')
ON DUPLICATE KEY UPDATE salary = 62000;


#Check the updated salary
SELECT salary FROM employees WHERE emp_id = 101;


#Undo the upsert practice
ROLLBACK;


#Replace the conflicting archive row
REPLACE INTO employee_archive
(emp_id, emp_name, dept_id, salary, city)
VALUES (101, 'Asha', 1, 63000, 'Bangalore');


#Check the replaced salary
SELECT salary FROM employee_archive WHERE emp_id = 101;


#Drop the archive table
DROP TABLE employee_archive;


-- DRL / DQL: SELECT

#Read all columns from employees
SELECT * FROM employees ORDER BY emp_id;


#Read selected columns
SELECT emp_name, salary FROM employees ORDER BY emp_id;


#Use aliases for column names
SELECT emp_name AS employee, salary AS monthly_salary
FROM employees ORDER BY emp_id;


#Display unique department IDs
SELECT DISTINCT dept_id FROM employees ORDER BY dept_id;


#Calculate annual salary
SELECT emp_name, salary * 12 AS annual_salary
FROM employees WHERE emp_id = 101;


-- DRL / DQL: WHERE AND FILTERING

#Find employees with salary 55000 or more
SELECT emp_name FROM employees WHERE salary >= 55000;


#Find Bangalore employees with salary above 55000
SELECT emp_name FROM employees
WHERE city = 'Bangalore' AND salary > 55000;


#Find employees from Pune or Mysore
SELECT emp_name FROM employees
WHERE city = 'Pune' OR city = 'Mysore';


#Find employees with salary between 45000 and 55000
SELECT emp_name FROM employees
WHERE salary BETWEEN 45000 AND 55000;


#Find employees in department 1 or 3
SELECT emp_name FROM employees WHERE dept_id IN (1, 3);


#Find employees whose name starts with A
SELECT emp_name FROM employees WHERE emp_name LIKE 'A%';


#Find employees without a department
SELECT emp_name FROM employees WHERE dept_id IS NULL;


-- DRL / DQL: ORDER BY, LIMIT AND FUNCTIONS

#Display top three employees by salary
SELECT emp_name, salary FROM employees
ORDER BY salary DESC, emp_id ASC LIMIT 3;


#Display two employees after skipping the first two rows
SELECT emp_name FROM employees
ORDER BY emp_id LIMIT 2 OFFSET 2;


#Use string and number functions
SELECT UPPER(emp_name), LOWER(city),
       CHAR_LENGTH(emp_name), ROUND(salary, 0)
FROM employees WHERE emp_id = 101;


#Display current date and time
SELECT NOW() AS current_datetime, CURDATE() AS today;


#Replace NULL city with Unknown
SELECT emp_name, COALESCE(city, 'Unknown') AS city_name
FROM employees WHERE emp_id = 106;


-- DRL / DQL: AGGREGATE FUNCTIONS, GROUP BY AND HAVING

#Display aggregate values for all employees
SELECT COUNT(*) AS total, COUNT(dept_id) AS assigned,
       SUM(salary) AS total_salary, ROUND(AVG(salary), 2) AS avg_salary,
       MIN(salary) AS min_salary, MAX(salary) AS max_salary
FROM employees;


#Count employees and average salary by department
SELECT dept_id, COUNT(*) AS employee_count,
       ROUND(AVG(salary), 2) AS avg_salary
FROM employees
WHERE dept_id IS NOT NULL
GROUP BY dept_id
HAVING COUNT(*) >= 2
ORDER BY dept_id;


-- DRL / DQL: JOINS

#Display employees with matching department names
SELECT e.emp_name, d.dept_name
FROM employees e
INNER JOIN departments d ON e.dept_id = d.dept_id
ORDER BY e.emp_id;


#Display all employees and their department names
SELECT e.emp_name, d.dept_name
FROM employees e
LEFT JOIN departments d ON e.dept_id = d.dept_id
ORDER BY e.emp_id;


#Display all departments and matching employees
SELECT e.emp_name, d.dept_name
FROM employees e
RIGHT JOIN departments d ON e.dept_id = d.dept_id
ORDER BY d.dept_id, e.emp_id;


-- DRL / DQL: CROSS JOIN AND SUBQUERIES

#Count all employee and department combinations
SELECT COUNT(*) AS pairs FROM employees CROSS JOIN departments;


#Find departments without employees
SELECT d.dept_name FROM departments d
LEFT JOIN employees e ON e.dept_id = d.dept_id
WHERE e.emp_id IS NULL;


#Find employees earning above the average salary
SELECT emp_name, salary FROM employees
WHERE salary > (SELECT AVG(salary) FROM employees)
ORDER BY salary DESC;


#Find employees who belong to IT department
SELECT emp_name FROM employees
WHERE dept_id IN (
    SELECT dept_id FROM departments WHERE dept_name = 'IT'
);


#Find departments that have employees
SELECT d.dept_name FROM departments d
WHERE EXISTS (
    SELECT 1 FROM employees e WHERE e.dept_id = d.dept_id
);


-- DRL / DQL: UNION, FULL OUTER JOIN EQUIVALENT, CTE AND WINDOW FUNCTION

#Combine department IDs without duplicates
SELECT dept_id FROM employees WHERE dept_id IS NOT NULL
UNION
SELECT dept_id FROM departments
ORDER BY dept_id;


#Combine department IDs including duplicates
SELECT dept_id FROM employees WHERE dept_id IS NOT NULL
UNION ALL
SELECT dept_id FROM departments
ORDER BY dept_id;


#Get a FULL OUTER JOIN result using LEFT JOIN and UNION ALL
SELECT e.emp_name, d.dept_name FROM employees e
LEFT JOIN departments d ON e.dept_id = d.dept_id
UNION ALL
SELECT e.emp_name, d.dept_name FROM departments d
LEFT JOIN employees e ON e.dept_id = d.dept_id
WHERE e.emp_id IS NULL;


#Use a CTE to find employees earning above average
WITH avg_pay AS (SELECT AVG(salary) AS av FROM employees)
SELECT e.emp_name FROM employees e CROSS JOIN avg_pay
WHERE e.salary > avg_pay.av;


#Rank employees by salary
SELECT emp_name, salary,
       RANK() OVER (ORDER BY salary DESC) AS salary_rank
FROM employees ORDER BY salary_rank;


-- TCL: TRANSACTIONS, COMMIT AND ROLLBACK

#Create bank accounts table
CREATE TABLE bank_accounts (
    account_id INT PRIMARY KEY,
    holder VARCHAR(40) NOT NULL,
    balance DECIMAL(10,2) NOT NULL CHECK (balance >= 0)
) ENGINE=InnoDB;


#Insert bank account records
INSERT INTO bank_accounts VALUES
(1, 'Asha', 10000), (2, 'Ravi', 5000);


#Start the bank transfer transaction
START TRANSACTION;


#Deduct 2000 from Asha account
UPDATE bank_accounts SET balance = balance - 2000 WHERE account_id = 1;


#Add 2000 to Ravi account
UPDATE bank_accounts SET balance = balance + 2000 WHERE account_id = 2;


#Check account balances before commit
SELECT * FROM bank_accounts ORDER BY account_id;


#Save the bank transfer permanently
COMMIT;


-- TCL: ROLLBACK AND SAVEPOINT

#Start a transaction and make a temporary change
START TRANSACTION;


#Deduct 1000 from Asha account
UPDATE bank_accounts SET balance = balance - 1000 WHERE account_id = 1;


#Undo the transaction
ROLLBACK;


#Check balances after rollback
SELECT * FROM bank_accounts ORDER BY account_id;


#Start a transaction for savepoint practice
START TRANSACTION;


#Add 500 to Asha account
UPDATE bank_accounts SET balance = balance + 500 WHERE account_id = 1;


#Create a savepoint
SAVEPOINT after_deposit;


#Deduct 1000 from Ravi account
UPDATE bank_accounts SET balance = balance - 1000 WHERE account_id = 2;


#Rollback changes after the savepoint
ROLLBACK TO SAVEPOINT after_deposit;


#Release the savepoint
RELEASE SAVEPOINT after_deposit;


#Commit the deposit
COMMIT;


#Check balances after savepoint practice
SELECT * FROM bank_accounts ORDER BY account_id;


#Check autocommit setting
SELECT @@autocommit;


#Disable autocommit
SET autocommit = 0;


#Add 100 to Asha account
UPDATE bank_accounts SET balance = balance + 100 WHERE account_id = 1;


#Rollback the change
ROLLBACK;


#Enable autocommit again
SET autocommit = 1;


-- TCL: ACID AND TRANSACTION ISOLATION

#Check current transaction isolation level
SELECT @@transaction_isolation;


#Set isolation level for the next transaction
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;


#Start a transaction
START TRANSACTION;


#Lock and read Asha account
SELECT * FROM bank_accounts WHERE account_id = 1 FOR UPDATE;


#Rollback the transaction
ROLLBACK;


-- DCL: CREATE USER, GRANT AND REVOKE

#Create a local practice user
CREATE USER 'sql_student_demo'@'localhost'
IDENTIFIED BY 'REPLACE_WITH_A_STRONG_PASSWORD';


#Give SELECT permission on employees
GRANT SELECT ON sql_training.employees TO 'sql_student_demo'@'localhost';


#Check user permissions
SHOW GRANTS FOR 'sql_student_demo'@'localhost';


#Test SELECT permission using a separate student connection
SELECT emp_name, salary FROM sql_training.employees;


#Try UPDATE permission using the student connection
UPDATE sql_training.employees SET salary = 80000 WHERE emp_id = 101;


#Give UPDATE permission to the practice user
GRANT UPDATE ON sql_training.employees TO 'sql_student_demo'@'localhost';


#Remove UPDATE permission from the practice user
REVOKE UPDATE ON sql_training.employees FROM 'sql_student_demo'@'localhost';


#Check permissions after revoke
SHOW GRANTS FOR 'sql_student_demo'@'localhost';


-- DCL: ROLES, PRIVILEGE SCOPE AND CLEANUP
-- Run account-management statements as an authorized administrator.

#Create a practice reader role
CREATE ROLE 'sql_readers_demo';


#Give SELECT permission on departments to the role
GRANT SELECT ON sql_training.departments TO 'sql_readers_demo';


#Assign the role to the practice user
GRANT 'sql_readers_demo' TO 'sql_student_demo'@'localhost';


#Set the role as the default role
SET DEFAULT ROLE 'sql_readers_demo' TO 'sql_student_demo'@'localhost';


#Remove the role from the practice user
REVOKE 'sql_readers_demo' FROM 'sql_student_demo'@'localhost';


#Remove SELECT permission from employees
REVOKE SELECT ON sql_training.employees FROM 'sql_student_demo'@'localhost';


#Change the practice user's password
ALTER USER 'sql_student_demo'@'localhost'
IDENTIFIED BY 'REPLACE_WITH_A_NEW_STRONG_PASSWORD';


#Drop the practice user
DROP USER 'sql_student_demo'@'localhost';


#Drop the practice role
DROP ROLE 'sql_readers_demo';


-- PRACTICAL APPLICATION: EMPLOYEE CRUD WORKFLOW

#Start the CRUD transaction
START TRANSACTION;


#Create a new employee
INSERT INTO employees (emp_id, emp_name, dept_id, salary, city)
VALUES (110, 'Priya', 1, 58000, 'Bangalore');


#Read the new employee
SELECT * FROM employees WHERE emp_id = 110;


#Update the employee salary
UPDATE employees SET salary = 61000 WHERE emp_id = 110;


#Read employee name and updated salary
SELECT emp_name, salary FROM employees WHERE emp_id = 110;


#Delete the employee
DELETE FROM employees WHERE emp_id = 110;


#Check whether the employee still exists
SELECT COUNT(*) AS found FROM employees WHERE emp_id = 110;


#Commit the CRUD transaction
COMMIT;


-- QUICK REFERENCE: EXPLAIN

#Check the execution plan for an employee query
EXPLAIN SELECT emp_id, emp_name
FROM employees WHERE emp_id = 101;


-- PRACTICE EXERCISES: TASKS 1 TO 12

-- SOLUTIONS: TASKS 1 TO 8

#1 Create the products practice table
CREATE TABLE products_practice (
    id INT PRIMARY KEY,
    name VARCHAR(60) NOT NULL,
    price DECIMAL(10,2) CHECK (price >= 0),
    stock INT
);


#2 Add category column
ALTER TABLE products_practice ADD category VARCHAR(30);


#2 Rename category column to product_type
ALTER TABLE products_practice RENAME COLUMN category TO product_type;


#3 Insert Laptop and Mouse records
INSERT INTO products_practice
(id, name, price, stock, product_type) VALUES
(1, 'Laptop', 50000, 10, 'Electronics'),
(2, 'Mouse', 500, 50, 'Accessories');


#4 Update Mouse price
UPDATE products_practice SET price = 650 WHERE id = 2;


#4 Delete Laptop record
DELETE FROM products_practice WHERE id = 1;


#5 Find Bangalore employees earning above 55000
SELECT emp_name FROM employees
WHERE city = 'Bangalore' AND salary > 55000;


#6 Find the second-highest distinct salary
SELECT DISTINCT salary FROM employees
ORDER BY salary DESC LIMIT 1 OFFSET 1;


#7 Count employees in each department including empty departments
SELECT d.dept_name, COUNT(e.emp_id) AS total
FROM departments d LEFT JOIN employees e ON e.dept_id = d.dept_id
GROUP BY d.dept_id, d.dept_name ORDER BY d.dept_id;


#8 Find employees earning above company average
SELECT emp_name FROM employees
WHERE salary > (SELECT AVG(salary) FROM employees);


-- SOLUTIONS: TASKS 9 TO 12

#9 Start a transaction and update Asha salary
START TRANSACTION;


#9 Change Asha salary to 90000
UPDATE employees SET salary = 90000 WHERE emp_id = 101;


#9 Undo the salary update
ROLLBACK;


#10 Start a transaction for partial rollback
START TRANSACTION;


#10 Add 1000 to Ravi bank balance
UPDATE bank_accounts SET balance = balance + 1000 WHERE account_id = 2;


#10 Create a savepoint
SAVEPOINT credited;


#10 Deduct 200 from Asha bank balance
UPDATE bank_accounts SET balance = balance - 200 WHERE account_id = 1;


#10 Rollback to the savepoint
ROLLBACK TO SAVEPOINT credited;


#10 Commit the transaction
COMMIT;


#11 Create a read-only practice user
CREATE USER 'practice_reader_demo'@'localhost'
IDENTIFIED BY 'REPLACE_WITH_A_STRONG_PASSWORD';


#11 Give SELECT permission on employees
GRANT SELECT ON sql_training.employees TO 'practice_reader_demo'@'localhost';


#11 Check the reader permissions
SHOW GRANTS FOR 'practice_reader_demo'@'localhost';


#11 Remove SELECT permission
REVOKE SELECT ON sql_training.employees FROM 'practice_reader_demo'@'localhost';


#11 Drop the practice reader user
DROP USER 'practice_reader_demo'@'localhost';


#12 Check whether products_practice exists
SHOW TABLES LIKE 'products_practice';


#12 Drop the products practice table
DROP TABLE products_practice;
