USE hr_attrition;
SHOW COLUMNS FROM `hr-employee-attrition`;

ALTER TABLE hr_employee_attrition 
CHANGE COLUMN `๏ปฟAge` `Age` INT;
SHOW COLUMNS FROM hr_employee_attrition;

SELECT count(*) FROM hr_employee_attrition;

SHOW TABLES;

-- 1. departments
CREATE TABLE departments (
    DepartmentID INT AUTO_INCREMENT PRIMARY KEY,
    Department VARCHAR(50),
    JobRole VARCHAR(50),
    JobLevel INT
);

INSERT INTO departments (Department, JobRole, JobLevel)
SELECT DISTINCT Department, JobRole, JobLevel
FROM hr_employee_attrition;

-- 2. employees
CREATE TABLE employees (
    EmployeeNumber INT PRIMARY KEY,
    Age INT,
    Gender VARCHAR(10),
    MaritalStatus VARCHAR(20),
    Education INT,
    EducationField VARCHAR(50),
    DistanceFromHome INT,
    DepartmentID INT,
    FOREIGN KEY (DepartmentID) REFERENCES departments(DepartmentID)
);

INSERT INTO employees (EmployeeNumber, Age, Gender, MaritalStatus, Education, EducationField, DistanceFromHome, DepartmentID)
SELECT h.EmployeeNumber, h.Age, h.Gender, h.MaritalStatus, h.Education, h.EducationField, h.DistanceFromHome, d.DepartmentID
FROM hr_employee_attrition h
JOIN departments d 
    ON h.Department = d.Department 
    AND h.JobRole = d.JobRole 
    AND h.JobLevel = d.JobLevel;

-- 3. job_history
CREATE TABLE job_history (
    EmployeeNumber INT PRIMARY KEY,
    YearsAtCompany INT,
    YearsInCurrentRole INT,
    YearsSinceLastPromotion INT,
    YearsWithCurrManager INT,
    NumCompaniesWorked INT,
    TotalWorkingYears INT,
    FOREIGN KEY (EmployeeNumber) REFERENCES employees(EmployeeNumber)
);

INSERT INTO job_history
SELECT EmployeeNumber, YearsAtCompany, YearsInCurrentRole, YearsSinceLastPromotion, YearsWithCurrManager, NumCompaniesWorked, TotalWorkingYears
FROM hr_employee_attrition;

-- 4. compensation
CREATE TABLE compensation (
    EmployeeNumber INT PRIMARY KEY,
    MonthlyIncome INT,
    DailyRate INT,
    HourlyRate INT,
    MonthlyRate INT,
    PercentSalaryHike INT,
    StockOptionLevel INT,
    OverTime VARCHAR(5),
    FOREIGN KEY (EmployeeNumber) REFERENCES employees(EmployeeNumber)
);

INSERT INTO compensation
SELECT EmployeeNumber, MonthlyIncome, DailyRate, HourlyRate, MonthlyRate, PercentSalaryHike, StockOptionLevel, OverTime
FROM hr_employee_attrition;

-- 5. performance
CREATE TABLE performance (
    EmployeeNumber INT PRIMARY KEY,
    PerformanceRating INT,
    JobSatisfaction INT,
    EnvironmentSatisfaction INT,
    RelationshipSatisfaction INT,
    WorkLifeBalance INT,
    JobInvolvement INT,
    TrainingTimesLastYear INT,
    FOREIGN KEY (EmployeeNumber) REFERENCES employees(EmployeeNumber)
);

INSERT INTO performance
SELECT EmployeeNumber, PerformanceRating, JobSatisfaction, EnvironmentSatisfaction, RelationshipSatisfaction, WorkLifeBalance, JobInvolvement, TrainingTimesLastYear
FROM hr_employee_attrition;

-- 6. attrition
CREATE TABLE attrition (
    EmployeeNumber INT PRIMARY KEY,
    Attrition VARCHAR(5),
    BusinessTravel VARCHAR(30),
    FOREIGN KEY (EmployeeNumber) REFERENCES employees(EmployeeNumber)
);

INSERT INTO attrition
SELECT EmployeeNumber, Attrition, BusinessTravel
FROM hr_employee_attrition;

USE hr_attrition;
SHOW TABLES;

SELECT COUNT(*) FROM departments;
SELECT COUNT(*) FROM employees;
SELECT COUNT(*) FROM job_history;
SELECT COUNT(*) FROM compensation;
SELECT COUNT(*) FROM performance;
SELECT COUNT(*) FROM attrition;

