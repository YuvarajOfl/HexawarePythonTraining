-- SETUP: CHECK MYSQL VERSION AND SETTINGS

#Check MySQL version
SELECT VERSION() AS mysql_version;


#Check current SQL mode
SELECT @@SESSION.sql_mode AS sql_mode;


#Check foreign key checks
SELECT @@SESSION.foreign_key_checks AS fk_enabled;


-- SETUP: CREATE DATABASE AND TRIAL TABLE

#Create practice database
CREATE DATABASE IF NOT EXISTS ConstraintsTrainingDB;


#Select practice database
USE ConstraintsTrainingDB;


#Check active database
SELECT DATABASE() AS active_database;

 
#Show tables
SHOW TABLES;


#Create trial table
CREATE TABLE TrialLab (
    id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL
) ENGINE=InnoDB;


#Describe trial table
DESC TrialLab;


#Show complete table definition
SHOW CREATE TABLE TrialLab;


-- PRIMARY KEY: CREATE, INSERT AND TEST

#Create primary key table
CREATE TABLE PrimaryKeyLab (
    eid INT PRIMARY KEY,
    name VARCHAR(100)
) ENGINE=InnoDB;


#Insert valid records
INSERT INTO PrimaryKeyLab VALUES (1, 'Rahul'), (2, 'Priya');


#Display records
SELECT * FROM PrimaryKeyLab ORDER BY eid;


#Read record using primary key
SELECT * FROM PrimaryKeyLab WHERE eid = 1;


#Update record using primary key
UPDATE PrimaryKeyLab SET name = 'Rahul Kumar' WHERE eid = 1;


#Check updated record
SELECT * FROM PrimaryKeyLab WHERE eid = 1;


-- UNIQUE: PREVENT DUPLICATE VALUES

#Create table with two unique constraints
CREATE TABLE UniqueLab (
    eid INT PRIMARY KEY,
    employee_code VARCHAR(10) NOT NULL,
    email VARCHAR(100),
    UNIQUE KEY uq_ul_code (employee_code),
    UNIQUE KEY uq_ul_email (email)
) ENGINE=InnoDB;


#Insert valid records
INSERT INTO UniqueLab VALUES
(1, 'E001', 'rahul@lab.test'),
(2, 'E002', 'priya@lab.test');


#Display unique records
SELECT * FROM UniqueLab ORDER BY eid;


#Insert multiple NULL values in nullable UNIQUE column
INSERT INTO UniqueLab VALUES (5, 'E005', NULL), (6, 'E006', NULL);


#Display records including NULL emails
SELECT eid, employee_code, email FROM UniqueLab ORDER BY eid;


-- NOT NULL: REQUIRED AND OPTIONAL COLUMNS

#Create table with required and optional columns
CREATE TABLE NotNullLab (
    id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    salary DECIMAL(10,2) NOT NULL,
    phone VARCHAR(20) NULL
) ENGINE=InnoDB;


#Insert valid record with NULL phone
INSERT INTO NotNullLab VALUES (1, 'Rahul', 35000, NULL);


#Display inserted record
SELECT * FROM NotNullLab;


#Insert empty string and zero to show they are not NULL
INSERT INTO NotNullLab VALUES (4, '', 0, NULL);


#Display name and salary
SELECT id, name, salary FROM NotNullLab ORDER BY id;


#Create table requiring a nonblank name
CREATE TABLE NonBlankNameLab (
    id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    CONSTRAINT ck_nbn_name CHECK (CHAR_LENGTH(TRIM(name)) > 0)
) ENGINE=InnoDB;


#Insert valid name
INSERT INTO NonBlankNameLab VALUES (1, 'Asha');


-- CHECK: ENFORCE BUSINESS CONDITIONS

#Create table with age and salary checks
CREATE TABLE CheckLab (
    eid INT PRIMARY KEY,
    age INT NOT NULL,
    salary DECIMAL(10,2) NOT NULL,
    CONSTRAINT ck_cl_age CHECK (age BETWEEN 18 AND 65),
    CONSTRAINT ck_cl_salary CHECK (salary >= 25000)
) ENGINE=InnoDB;


#Insert valid age and salary
INSERT INTO CheckLab VALUES (1, 25, 35000);


#Create table to test CHECK with NULL
CREATE TABLE CheckNullLab (
    id INT PRIMARY KEY,
    age INT CHECK (age >= 18)
) ENGINE=InnoDB;


#Insert NULL age because CHECK evaluates to UNKNOWN
INSERT INTO CheckNullLab VALUES (1, NULL);


#Display NULL age record
SELECT * FROM CheckNullLab;


-- DEFAULT: SUPPLY A VALUE WHEN OMITTED

#Create table with default values
CREATE TABLE DefaultLab (
    eid INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    designation VARCHAR(30) NOT NULL DEFAULT 'Trainee',
    salary DECIMAL(10,2) NOT NULL DEFAULT 25000.00,
    city VARCHAR(50) DEFAULT 'Bengaluru'
) ENGINE=InnoDB;


#Insert record and use defaults automatically
INSERT INTO DefaultLab (eid, name) VALUES (1, 'Rahul');


#Insert record using DEFAULT keyword
INSERT INTO DefaultLab (eid, name, designation, salary, city)
VALUES (2, 'Priya', DEFAULT, 45000, NULL);


#Display records with default values
SELECT * FROM DefaultLab ORDER BY eid;


#Reset salary to default value
UPDATE DefaultLab SET salary = DEFAULT WHERE eid = 2;


#Check updated salary
SELECT salary FROM DefaultLab WHERE eid = 2;


-- AUTO_INCREMENT: AUTOMATIC ID GENERATION

#Create table with auto increment primary key
CREATE TABLE AutoIdLab (
    eid INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL
) ENGINE=InnoDB;


#Insert records without IDs
INSERT INTO AutoIdLab (name) VALUES ('Rahul'), ('Priya');


#Display generated IDs
SELECT * FROM AutoIdLab ORDER BY eid;


#Check first generated ID
SELECT LAST_INSERT_ID() AS first_generated_id;


#Delete second record
DELETE FROM AutoIdLab WHERE eid = 2;


#Insert another record
INSERT INTO AutoIdLab (name) VALUES ('Sneha');


#Display records and observe ID gap
SELECT * FROM AutoIdLab ORDER BY eid;


#Count records
SELECT COUNT(*) AS total_records FROM AutoIdLab;


#Find highest generated ID
SELECT MAX(eid) AS highest_id FROM AutoIdLab;


-- FOREIGN KEY: RESTRICT AND NO ACTION

#Create department parent table
CREATE TABLE DeptRestrict (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(50) NOT NULL
) ENGINE=InnoDB;


#Create employee child table with RESTRICT
CREATE TABLE EmpRestrict (
    eid INT PRIMARY KEY,
    name VARCHAR(100),
    dept_id INT,
    CONSTRAINT fk_er_dept FOREIGN KEY (dept_id)
        REFERENCES DeptRestrict(dept_id)
        ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB;


#Insert parent departments
INSERT INTO DeptRestrict VALUES (10, 'Engineering'), (20, 'QA');


#Insert employees with valid references and one NULL department
INSERT INTO EmpRestrict VALUES (1, 'Rahul', 10), (2, 'Priya', 20), (3, 'Meera', NULL);


#Display departments
SELECT * FROM DeptRestrict ORDER BY dept_id;


#Display employees
SELECT * FROM EmpRestrict ORDER BY eid;


#Start transaction for department reassignment
START TRANSACTION;


#Move Rahul to QA
UPDATE EmpRestrict SET dept_id = 20 WHERE eid = 1;


#Delete unreferenced Engineering department
DELETE FROM DeptRestrict WHERE dept_id = 10;


#Check employee records before rollback
SELECT * FROM EmpRestrict ORDER BY eid;


#Undo reassignment and department deletion
ROLLBACK;


#Check restored departments
SELECT * FROM DeptRestrict ORDER BY dept_id;


#Check restored employees
SELECT * FROM EmpRestrict ORDER BY eid;


-- FOREIGN KEY: CASCADE ACTION

#Create parent table for cascade practice
CREATE TABLE DeptCascade (dept_id INT PRIMARY KEY) ENGINE=InnoDB;


#Create child table with cascade actions
CREATE TABLE EmpCascade (
    eid INT PRIMARY KEY,
    dept_id INT NOT NULL,
    CONSTRAINT fk_ec_dept FOREIGN KEY (dept_id)
        REFERENCES DeptCascade(dept_id)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;


#Insert parent department IDs
INSERT INTO DeptCascade VALUES (10), (20);


#Insert employee references
INSERT INTO EmpCascade VALUES (1, 10), (2, 10), (3, 20);


#Check initial employee records
SELECT * FROM EmpCascade ORDER BY eid;


#Start transaction for cascade demonstration
START TRANSACTION;


#Update parent department ID from 10 to 30
UPDATE DeptCascade SET dept_id = 30 WHERE dept_id = 10;


#Check automatic update in child table
SELECT * FROM EmpCascade ORDER BY eid;


#Delete parent department 30
DELETE FROM DeptCascade WHERE dept_id = 30;


#Check automatic deletion in child table
SELECT * FROM EmpCascade ORDER BY eid;


#Rollback cascade changes
ROLLBACK;


#Check restored cascade records
SELECT * FROM EmpCascade ORDER BY eid;


-- FOREIGN KEY: SET NULL ACTION

#Create parent table for SET NULL
CREATE TABLE DeptNull (dept_id INT PRIMARY KEY) ENGINE=InnoDB;


#Create child table with SET NULL action
CREATE TABLE EmpNull (
    eid INT PRIMARY KEY,
    dept_id INT NULL,
    CONSTRAINT fk_en_dept FOREIGN KEY (dept_id)
        REFERENCES DeptNull(dept_id)
        ON DELETE SET NULL ON UPDATE SET NULL
) ENGINE=InnoDB;


#Insert parent departments
INSERT INTO DeptNull VALUES (10), (20);


#Insert employee records
INSERT INTO EmpNull VALUES (1, 10), (2, 10), (3, 20);


#Start transaction for SET NULL demonstration
START TRANSACTION;


#Delete department 10
DELETE FROM DeptNull WHERE dept_id = 10;


#Check employees whose department became NULL
SELECT * FROM EmpNull ORDER BY eid;


#Rollback SET NULL changes
ROLLBACK;


#Check restored employee department IDs
SELECT * FROM EmpNull ORDER BY eid;


-- COMPOSITE PRIMARY KEY

#Create enrollment table with composite primary key
CREATE TABLE EnrollmentLab (
    student_id INT,
    course_id INT,
    enrolled_date DATE NOT NULL,
    PRIMARY KEY (student_id, course_id)
) ENGINE=InnoDB;


#Insert valid student and course combinations
INSERT INTO EnrollmentLab VALUES
(1, 101, '2026-01-10'),
(1, 102, '2026-01-10'),
(2, 101, '2026-01-11');


#EXPECTED ERROR: Duplicate student and course pair
-- INSERT INTO EnrollmentLab VALUES (1, 101, '2026-02-01');


#Display enrollment records
SELECT * FROM EnrollmentLab ORDER BY student_id, course_id;


-- COMPOSITE UNIQUE KEY

#Create booking table with composite unique key
CREATE TABLE BookingLab (
    booking_id INT AUTO_INCREMENT PRIMARY KEY,
    room_no INT NOT NULL,
    booking_date DATE NOT NULL,
    UNIQUE KEY uq_bl_room_date (room_no, booking_date)
) ENGINE=InnoDB;


#Insert same room bookings on different dates
INSERT INTO BookingLab (room_no, booking_date)
VALUES (101, '2026-01-10'), (101, '2026-01-11');


#EXPECTED ERROR: Same room and date pair
-- INSERT INTO BookingLab (room_no, booking_date) VALUES (101, '2026-01-10');


#Display room bookings
SELECT * FROM BookingLab ORDER BY booking_id;


-- FULL EMPLOYEE MANAGEMENT SCHEMA: COMBINE CONSTRAINTS

#Create Department table
CREATE TABLE Department (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(50) NOT NULL,
    UNIQUE KEY uq_dept_name (dept_name)
) ENGINE=InnoDB;


#Create Employee table with all main constraints
CREATE TABLE Employee (
    eid INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(120) NOT NULL,
    age INT NOT NULL,
    salary DECIMAL(10,2) NOT NULL DEFAULT 25000.00,
    designation VARCHAR(50) NOT NULL DEFAULT 'Trainee',
    dept_id INT NULL,
    UNIQUE KEY uq_emp_email (email),
    CONSTRAINT ck_emp_name CHECK (CHAR_LENGTH(TRIM(name)) > 0),
    CONSTRAINT ck_emp_age CHECK (age BETWEEN 18 AND 65),
    CONSTRAINT ck_emp_salary CHECK (salary >= 25000),
    CONSTRAINT fk_emp_department FOREIGN KEY (dept_id)
        REFERENCES Department(dept_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;


#Describe Department table
DESC Department;


#Describe Employee table
DESC Employee;


#Show complete Employee table definition
SHOW CREATE TABLE Employee;


-- FULL EMPLOYEE MANAGEMENT: INSERT VALID DATA

#Insert department records
INSERT INTO Department VALUES
(10, 'Engineering'), (20, 'QA'), (30, 'Operations'), (40, 'Finance');


#Insert employees with all details
INSERT INTO Employee (name, email, age, salary, designation, dept_id)
VALUES
('Rahul', 'rahul@lab.test', 25, 35000, 'Developer', 10),
('Priya', 'priya@lab.test', 28, 45000, 'Tester', 20),
('Kiran', 'kiran@lab.test', 30, 60000, 'Manager', 10);


#Insert employee using default salary and designation
INSERT INTO Employee (name, email, age, dept_id)
VALUES ('Sneha', 'sneha@lab.test', 24, NULL);


#Display employee records
SELECT eid, name, age, salary, designation, dept_id
FROM Employee ORDER BY eid;


#Display employees with department names using LEFT JOIN
SELECT e.name, e.designation, d.dept_name
FROM Employee e
LEFT JOIN Department d ON e.dept_id = d.dept_id
ORDER BY e.eid;


-- FULL EMPLOYEE MANAGEMENT: TEST INVALID DATA

#Check employee count after invalid examples
SELECT COUNT(*) AS employees FROM Employee;


-- ALTER TABLE: ADD CONSTRAINTS TO EXISTING TABLE

#Create table for ALTER practice
CREATE TABLE AlterLab (
    id INT NOT NULL,
    name VARCHAR(80),
    email VARCHAR(120),
    age INT,
    salary DECIMAL(10,2)
) ENGINE=InnoDB;


#Insert valid record before adding constraints
INSERT INTO AlterLab VALUES (1, 'Rahul', 'r@lab.test', 25, 35000);


#Add primary key
ALTER TABLE AlterLab ADD PRIMARY KEY (id);


#Add unique index on email
ALTER TABLE AlterLab ADD UNIQUE INDEX uq_al_email (email);


#Add CHECK constraint on age
ALTER TABLE AlterLab ADD CONSTRAINT ck_al_age CHECK (age >= 18);


#Make name column NOT NULL
ALTER TABLE AlterLab MODIFY name VARCHAR(80) NOT NULL;


#Set default salary
ALTER TABLE AlterLab ALTER COLUMN salary SET DEFAULT 25000;


#Show updated table definition
SHOW CREATE TABLE AlterLab;


-- ALTER TABLE: REMOVE CONSTRAINTS

#Remove unique email index
ALTER TABLE AlterLab DROP INDEX uq_al_email;


#Remove age CHECK constraint
ALTER TABLE AlterLab DROP CHECK ck_al_age;


#Allow NULL in name column
ALTER TABLE AlterLab MODIFY name VARCHAR(80) NULL;


#Remove salary default
ALTER TABLE AlterLab ALTER COLUMN salary DROP DEFAULT;


#Remove primary key
ALTER TABLE AlterLab DROP PRIMARY KEY;


#Show table after removing constraints
SHOW CREATE TABLE AlterLab;


-- ALTER TABLE: DROP AND RE-ADD FOREIGN KEY

#Remove foreign key
ALTER TABLE EmpRestrict DROP FOREIGN KEY fk_er_dept;


#Add foreign key again
ALTER TABLE EmpRestrict
ADD CONSTRAINT fk_er_dept
FOREIGN KEY (dept_id) REFERENCES DeptRestrict(dept_id)
ON DELETE RESTRICT ON UPDATE RESTRICT;


#Show restored foreign key definition
SHOW CREATE TABLE EmpRestrict;


-- INSPECT CONSTRAINTS AND INDEXES

#Describe Employee table
DESC Employee;


#Show Employee table definition
SHOW CREATE TABLE Employee;


#Show Employee indexes
SHOW INDEX FROM Employee;


#List constraints on Employee table
SELECT constraint_name, constraint_type
FROM information_schema.table_constraints
WHERE table_schema = DATABASE() AND table_name = 'Employee';


#List key columns and referenced columns
SELECT constraint_name, column_name, referenced_table_name, referenced_column_name
FROM information_schema.key_column_usage
WHERE table_schema = DATABASE() AND table_name = 'Employee';


-- DATA QUALITY CHECKS BEFORE ADDING CONSTRAINTS

#Find duplicate email addresses
SELECT email, COUNT(*) AS total
FROM Employee
GROUP BY email
HAVING COUNT(*) > 1;


#Find missing names or invalid ages
SELECT * FROM Employee WHERE name IS NULL OR age < 18;


#Find employee references without matching department
SELECT e.eid, e.dept_id
FROM Employee e
LEFT JOIN Department d ON e.dept_id = d.dept_id
WHERE e.dept_id IS NOT NULL AND d.dept_id IS NULL;


-- SOLUTIONS: STUDENT TABLE AND CONSTRAINTS

#Create StudentPractice table with main rules
CREATE TABLE StudentPractice (
    id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    age INT NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    status VARCHAR(20) NOT NULL DEFAULT 'Active',
    CONSTRAINT ck_sp_age CHECK (age BETWEEN 18 AND 30)
) ENGINE=InnoDB;


#Insert valid student
INSERT INTO StudentPractice (id, name, age, email)
VALUES (1, 'Asha', 22, 'asha@lab.test');


#Display student and default status
SELECT id, name, status FROM StudentPractice;


-- SOLUTIONS: COURSE AND ENROLLMENT TABLES

#Create CoursePractice table
CREATE TABLE CoursePractice (
    course_id INT PRIMARY KEY,
    title VARCHAR(80) NOT NULL
) ENGINE=InnoDB;


#Create EnrollmentPractice with composite key and foreign keys
CREATE TABLE EnrollmentPractice (
    student_id INT,
    course_id INT,
    PRIMARY KEY (student_id, course_id),
    FOREIGN KEY (student_id) REFERENCES StudentPractice(id),
    FOREIGN KEY (course_id) REFERENCES CoursePractice(course_id)
) ENGINE=InnoDB;


#Insert another student
INSERT INTO StudentPractice (id, name, age, email)
VALUES (2, 'Ravi', 21, 'ravi@lab.test');


#Insert course
INSERT INTO CoursePractice VALUES (101, 'MySQL');


#Enroll two students in same course
INSERT INTO EnrollmentPractice VALUES (1, 101), (2, 101);


#Display course enrollments
SELECT * FROM EnrollmentPractice ORDER BY student_id, course_id;


-- SOLUTIONS: INSPECT, ADD AND DROP CHECK

#Show StudentPractice table definition
SHOW CREATE TABLE StudentPractice;


#List StudentPractice constraints
SELECT constraint_name, constraint_type
FROM information_schema.table_constraints
WHERE table_schema = DATABASE() AND table_name = 'StudentPractice';


#Add named status CHECK constraint
ALTER TABLE StudentPractice
ADD CONSTRAINT ck_sp_status CHECK (status IN ('Active', 'Inactive'));


#Remove named status CHECK constraint
ALTER TABLE StudentPractice DROP CHECK ck_sp_status;

