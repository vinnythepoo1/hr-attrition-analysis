SELECT 
    d.Department,
    COUNT(*) AS total_employees,
    SUM(CASE WHEN a.Attrition = 'Yes' THEN 1 ELSE 0 END) AS attrition_count,
    ROUND(SUM(CASE WHEN a.Attrition = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS attrition_rate_pct
FROM employees e
JOIN departments d ON e.DepartmentID = d.DepartmentID
JOIN attrition a ON e.EmployeeNumber = a.EmployeeNumber
GROUP BY d.Department
ORDER BY attrition_rate_pct DESC;

WITH role_attrition AS (
    SELECT 
        d.JobRole,
        COUNT(*) AS total,
        SUM(CASE WHEN a.Attrition = 'Yes' THEN 1 ELSE 0 END) AS left_count,
        ROUND(SUM(CASE WHEN a.Attrition = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS rate
    FROM employees e
    JOIN departments d ON e.DepartmentID = d.DepartmentID
    JOIN attrition a ON e.EmployeeNumber = a.EmployeeNumber
    GROUP BY d.JobRole
)
SELECT 
    JobRole,
    total,
    left_count,
    rate,
    RANK() OVER (ORDER BY rate DESC) AS attrition_rank
FROM role_attrition;

SELECT 
    e.EmployeeNumber,
    d.JobRole,
    c.MonthlyIncome,
    ROUND(AVG(c.MonthlyIncome) OVER (PARTITION BY d.JobRole), 0) AS avg_income_in_role,
    ROUND(c.MonthlyIncome - AVG(c.MonthlyIncome) OVER (PARTITION BY d.JobRole), 0) AS diff_from_avg
FROM employees e
JOIN departments d ON e.DepartmentID = d.DepartmentID
JOIN compensation c ON e.EmployeeNumber = c.EmployeeNumber
ORDER BY d.JobRole, diff_from_avg ASC;

SELECT 
    e.EmployeeNumber,
    d.Department,
    c.MonthlyIncome,
    a.Attrition
FROM employees e
JOIN departments d ON e.DepartmentID = d.DepartmentID
JOIN compensation c ON e.EmployeeNumber = c.EmployeeNumber
JOIN attrition a ON e.EmployeeNumber = a.EmployeeNumber
WHERE c.MonthlyIncome < (
    SELECT AVG(c2.MonthlyIncome)
    FROM employees e2
    JOIN departments d2 ON e2.DepartmentID = d2.DepartmentID
    JOIN compensation c2 ON e2.EmployeeNumber = c2.EmployeeNumber
    WHERE d2.Department = d.Department
)
ORDER BY d.Department, c.MonthlyIncome ASC;

SELECT 
    CASE 
        WHEN j.YearsAtCompany <= 2 THEN '0-2 years'
        WHEN j.YearsAtCompany <= 5 THEN '3-5 years'
        WHEN j.YearsAtCompany <= 10 THEN '6-10 years'
        ELSE '10+ years'
    END AS tenure_bucket,
    COUNT(*) AS total,
    SUM(CASE WHEN a.Attrition = 'Yes' THEN 1 ELSE 0 END) AS attrition_count,
    ROUND(SUM(CASE WHEN a.Attrition = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS attrition_rate_pct
FROM job_history j
JOIN attrition a ON j.EmployeeNumber = a.EmployeeNumber
GROUP BY tenure_bucket
ORDER BY attrition_rate_pct DESC;

SELECT 
    c.OverTime,
    COUNT(*) AS total,
    SUM(CASE WHEN a.Attrition = 'Yes' THEN 1 ELSE 0 END) AS attrition_count,
    ROUND(SUM(CASE WHEN a.Attrition = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS attrition_rate_pct
FROM compensation c
JOIN attrition a ON c.EmployeeNumber = a.EmployeeNumber
GROUP BY c.OverTime;

CREATE VIEW vw_employee_attrition_summary AS
SELECT 
    e.EmployeeNumber,
    e.Age,
    e.Gender,
    d.Department,
    d.JobRole,
    d.JobLevel,
    j.YearsAtCompany,
    j.TotalWorkingYears,
    c.MonthlyIncome,
    c.OverTime,
    p.JobSatisfaction,
    p.WorkLifeBalance,
    a.Attrition,
    a.BusinessTravel
FROM employees e
JOIN departments d ON e.DepartmentID = d.DepartmentID
JOIN job_history j ON e.EmployeeNumber = j.EmployeeNumber
JOIN compensation c ON e.EmployeeNumber = c.EmployeeNumber
JOIN performance p ON e.EmployeeNumber = p.EmployeeNumber
JOIN attrition a ON e.EmployeeNumber = a.EmployeeNumber;

DELIMITER //

CREATE PROCEDURE GetAttritionByDepartment(IN dept_name VARCHAR(50))
BEGIN
    SELECT 
        d.Department,
        d.JobRole,
        COUNT(*) AS total_employees,
        SUM(CASE WHEN a.Attrition = 'Yes' THEN 1 ELSE 0 END) AS attrition_count,
        ROUND(SUM(CASE WHEN a.Attrition = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS attrition_rate_pct
    FROM employees e
    JOIN departments d ON e.DepartmentID = d.DepartmentID
    JOIN attrition a ON e.EmployeeNumber = a.EmployeeNumber
    WHERE d.Department = dept_name
    GROUP BY d.Department, d.JobRole
    ORDER BY attrition_rate_pct DESC;
END //
DELIMITER ;

DROP VIEW vw_employee_attrition_summary;

CREATE VIEW vw_employee_attrition_summary AS
SELECT 
    e.EmployeeNumber,
    e.Age,
    e.Gender,
    e.MaritalStatus,
    e.EducationField,
    d.Department,
    d.JobRole,
    d.JobLevel,
    j.YearsAtCompany,
    j.TotalWorkingYears,
    c.MonthlyIncome,
    c.OverTime,
    p.JobSatisfaction,
    p.WorkLifeBalance,
    a.Attrition,
    a.BusinessTravel
FROM employees e
JOIN departments d ON e.DepartmentID = d.DepartmentID
JOIN job_history j ON e.EmployeeNumber = j.EmployeeNumber
JOIN compensation c ON e.EmployeeNumber = c.EmployeeNumber
JOIN performance p ON e.EmployeeNumber = p.EmployeeNumber
JOIN attrition a ON e.EmployeeNumber = a.EmployeeNumber;
