-- DEFINITION FOR CTE
/*
Common Table Expression(CTE)
A CTE allows you to divide a complex SQL problem into smaller, manageable tasks,
give each task a name, and use their results to solve the final business problem. 
*/
-- THIS IS SINGLE CTE
-- syntax:
/*
WITH cte_name AS
(
SELECT COLUMN1, COLUMN2
FROM TABLE_NAME
)
SELECT * FROM CTE_NAME;
*/

/* 
WITH - keyword used to define a CTE.
CTE_NAME - Name given to the intermediate result.
AS - Defines the query associated with the CTE. 
Final SELECT - Consumes the CTE result. 
*/


-- break the problem statement :
/*
step 1: Calculate the average salary of each department. 
step 2: Compare every employee's salary with their department's average salary. 
step 3: Retrieve employees earning above their department average. 
*/

-- Approach 1 - using subquery:
SELECT E.EMPLOYEE_ID,E.FIRST_NAME,E.SALARY,E.DEPARTMENT_ID
FROM EMPLOYEES AS E
WHERE E.SALARY>
(SELECT AVG(SALARY) FROM EMPLOYEES WHERE DEPARTMENT_ID=E.DEPARTMENT_ID);

-- APPROACH 2 - USING CTE:
WITH DEPT_AVG AS
( 
SELECT DEPARTMENT_ID, AVG(SALARY) AS AVG_SALARY
FROM EMPLOYEES
WHERE DEPARTMENT_ID IS NOT NULL
GROUP BY DEPARTMENT_ID
)
SELECT E.EMPLOYEE_ID, E.FIRST_NAME, E.SALARY,E.DEPARTMENT_ID, AVG_SALARY
FROM EMPLOYEES AS E
JOIN DEPT_AVG AS D
ON E.DEPARTMENT_ID=D.DEPARTMENT_ID
WHERE E.SALARY>D.AVG_SALARY;

-- MULTIPLE CTEs
/* 
Business problem
The management wants to identify deparments where:
- At least five employees are working.
- The department's average salary is higher than the company's average salary.
- The report should include department name, employee count, total payroll and average salary.
*/

-- cte 1= dept summary count, sum, average
-- cte 2= company avg(salary) 

WITH DEPT_SUMMARY AS 
(
SELECT DEPARTMENT_ID,
COUNT(*) AS EMPLOYEE_COUNT,
SUM(SALARY) AS TOTAL_PAYROLL,
AVG(SALARY) AS AVG_SALARY
FROM EMPLOYEES
WHERE DEPARTMENT_ID IS NOT NULL
GROUP BY DEPARTMENT_ID
),
COMPANY_SUMMARY AS
(
SELECT AVG(SALARY) AS COMPANY_AVG
FROM EMPLOYEES
)
SELECT D.DEPARTMENT_NAME,DS.EMPLOYEE_COUNT,DS.TOTAL_PAYROLL,
ROUND(DS.AVG_SALARY,2) AS DEPT_AVG,
ROUND(CS.COMPANY_AVG,2) AS COMPANY_AVG
FROM DEPT_SUMMARY AS DS
JOIN DEPARTMENTS AS D
ON DS.DEPARTMENT_ID=D.DEPARTMENT_ID
CROSS JOIN COMPANY_SUMMARY CS
WHERE DS.EMPLOYEE_COUNT>=5
AND DS.AVG_SALARY > CS.COMPANY_AVG;

-- USE CASE 3 -- CTE with WINDOW functions
/*
Business problem
The HR Manager wants to identify the top three salary rank in every department for compensation analysis.

First, we calculate the salary rank of each employee within their department.
*/

with ranked_employees as 
(
select employee_id, first_name, department_id, salary,
dense_rank() over(partition by department_id order by salary desc) as salary_rank
from employees
where department_id is not null
)
select * from ranked_employees
where salary_rank <=3
order by department_id, salary_rank;

/*
RECURSIVE CTE:
CEO asks: "I want to see the full reporting chain 
- every employee, how many levels deep they are from me, and their path up to the top".
*/

WITH RECURSIVE ORG_CHART AS
(
-- ANCHOR: THE STARTING POINT - THE PERSON WITH NO MANAGER (THE PRESIDENT)
SELECT EMPLOYEE_ID, FIRST_NAME, LAST_NAME, MANAGER_ID, JOB_ID,
1 AS ORG_LEVEL,
CAST(FIRST_NAME AS CHAR(1000))
AS REPORTING_CHAIN
FROM EMPLOYEES
WHERE MANAGER_ID IS NULL
UNION ALL

-- RECURSIVE STEP : FIRST EMPLOYEES WHOSE MANAGER IS ALREADY ON THE TRAY,
-- MYSQL KEEPS RE-RUNNING THIS AGAINST THE NEWEST ROWS ADDED, UNTIL NOTHING NEW IS FOUND
SELECT E.EMPLOYEE_ID, E.FIRST_NAME, E.LAST_NAME, E.MANAGER_ID, E.JOB_ID, OC.ORG_LEVEL +1,
CONCAT(OC.REPORTING_CHAIN,'->',E.FIRST_NAME)
FROM EMPLOYEES E
INNER JOIN ORG_CHART OC
ON E.MANAGER_ID = OC.EMPLOYEE_ID
)
SELECT ORG_LEVEL, FIRST_NAME, LAST_NAME, JOB_ID, REPORTING_CHAIN 
FROM ORG_CHART
ORDER BY ORG_LEVEL, LAST_NAME;
